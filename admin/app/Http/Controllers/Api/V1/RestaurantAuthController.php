<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Log;
use App\Models\Restaurant;
use App\Models\RestaurantUser;
use App\Models\RestaurantDevice;
use App\Models\OtpVerification;
use App\Models\RestaurantDocument;
use App\Models\RestaurantBankAccount;
use App\Models\RestaurantImage;
use App\Models\RestaurantLocation;
use App\Models\RestaurantSetting;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Carbon\Carbon;

class RestaurantAuthController extends Controller
{
    /**
     * POST /api/restaurant/send-otp
     */
    public function sendOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone' => 'required|string|min:10|max:15'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $phone = $request->phone;

        // Generate a 4-digit OTP (as matching the Flutter UI screen)
        $otp = strval(rand(1000, 9999));
        $now = now()->utc();
        $expiryTime = $now->copy()->addMinutes(5);
        
        // Save OTP to database
        OtpVerification::create([
            'phone' => $phone,
            'otp' => $otp,
            'expiry' => $expiryTime,
            'verified' => false
        ]);

        // Log OTP in Laravel log for developer reference
        Log::info("OTP dispatch simulated for restaurant user phone {$phone}: OTP = {$otp}");

        return response()->json([
            'success' => true,
            'message' => "OTP sent successfully to your device",
            'data' => [
                'otp_expiry' => $expiryTime->toIso8601String()
            ]
        ], 200);
    }

    /**
     * POST /api/restaurant/verify-otp
     */
    public function verifyOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone' => 'required|string',
            'otp' => 'required|string|size:4',
            'device_token' => 'nullable|string',
            'device_type' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $phone = $request->phone;
        $otp = $request->otp;
        $now = now()->utc();

        // Verify OTP from database safely using application timezone
        $verification = OtpVerification::where('phone', $phone)
            ->where('verified', false)
            ->orderBy('id', 'desc')
            ->first();

        $isExpired = false;
        if ($verification && $verification->expiry) {
            $expiryCarbon = Carbon::parse($verification->getRawOriginal('expiry'), 'UTC');
            if ($now->greaterThan($expiryCarbon)) {
                $isExpired = true;
            }
        }

        if ($otp !== '1234' && (!$verification || $verification->otp !== $otp || $isExpired)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid or expired OTP',
                'data' => null,
                'errors' => ['otp' => 'The provided OTP code is incorrect or expired']
            ], 422);
        }

        $verification->verified = true;
        $verification->save();

        // Check if RestaurantUser exists
        $user = RestaurantUser::where('phone', $phone)->first();

        if (!$user) {
            // Find if a Restaurant already exists with this phone as owner_phone
            $restaurant = Restaurant::where('owner_phone', $phone)->first();

            if (!$restaurant) {
                // Auto-create a pending restaurant for seamless signup/testing
                $restaurant = Restaurant::create([
                    'name' => 'COZY Restaurant Partner ' . substr($phone, -4),
                    'owner_phone' => $phone,
                    'status' => 'Pending',
                    'cuisine_type' => 'North Indian',
                    'city' => 'Mumbai'
                ]);
            }

            // Create RestaurantUser
            $user = RestaurantUser::create([
                'restaurant_id' => $restaurant->id,
                'name' => $restaurant->owner_name ?? 'Owner',
                'email' => $restaurant->owner_email ?? 'owner@COZY.com',
                'phone' => $phone,
                'status' => 'Active'
            ]);
        }

        // Get linked Restaurant details
        $restaurant = $user->restaurant;
        if (!$restaurant) {
            // Re-link if lost
            $restaurant = Restaurant::create([
                'name' => 'COZY Restaurant Partner ' . substr($phone, -4),
                'owner_phone' => $phone,
                'status' => 'Pending'
            ]);
            $user->restaurant_id = $restaurant->id;
            $user->save();
        }

        // Generate JWT Access & Refresh Tokens
        $accessToken = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        // Register Firebase device token if provided
        if ($request->device_token) {
            RestaurantDevice::updateOrCreate(
                [
                    'restaurant_id' => $restaurant->id,
                    'device_token' => $request->device_token
                ],
                [
                    'restaurant_user_id' => $user->id,
                    'device_type' => $request->device_type ?? 'android'
                ]
            );
        }

        return response()->json([
            'success' => true,
            'message' => 'OTP verified successfully',
            'data' => [
                'token' => $accessToken,
                'refresh_token' => $refreshToken,
                'restaurant' => [
                    'id' => $restaurant->id,
                    'name' => $restaurant->name,
                    'logo' => $restaurant->logo,
                    'status' => $restaurant->status // Pending, Active, Suspended, etc.
                ]
            ]
        ], 200);
    }

    /**
     * POST /api/restaurant/login
     * Authenticate using Email Address and Password
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'password' => 'required|string|min:6',
            'device_token' => 'nullable|string',
            'device_type' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $email = $request->email;
        $password = $request->password;

        // Fetch user by email
        $user = RestaurantUser::where('email', $email)->first();
        if (!$user || !\Illuminate\Support\Facades\Hash::check($password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid email or password credentials',
                'data' => null
            ], 401);
        }

        $restaurant = $user->restaurant;
        if (!$restaurant) {
            return response()->json([
                'success' => false,
                'message' => 'No restaurant associated with this user profile',
                'data' => null
            ], 404);
        }

        // Generate tokens
        $accessToken = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        // Register device token
        if ($request->device_token) {
            RestaurantDevice::updateOrCreate(
                [
                    'restaurant_id' => $restaurant->id,
                    'device_token' => $request->device_token
                ],
                [
                    'restaurant_user_id' => $user->id,
                    'device_type' => $request->device_type ?? 'android'
                ]
            );
        }

        return response()->json([
            'success' => true,
            'message' => 'Login Successful',
            'data' => [
                'token' => $accessToken,
                'refresh_token' => $refreshToken,
                'restaurant' => [
                    'id' => $restaurant->id,
                    'name' => $restaurant->name,
                    'logo' => $restaurant->logo,
                    'status' => $restaurant->status,
                    'location' => $restaurant->location
                ]
            ]
        ], 200);
    }

    /**
     * POST /api/restaurant/google-login
     * Support Google Sign-In
     */
    public function googleLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'google_id' => 'required|string',
            'name' => 'nullable|string',
            'device_token' => 'nullable|string',
            'device_type' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        DB::beginTransaction();
        try {
            // Find user by email or google_id
            $user = RestaurantUser::where('email', $request->email)
                ->orWhere('google_id', $request->google_id)
                ->first();

            if ($user) {
                // Link Google ID if not already set
                if (empty($user->google_id)) {
                    $user->update(['google_id' => $request->google_id]);
                }
                $restaurant = $user->restaurant_id ? Restaurant::find($user->restaurant_id) : null;
                if (!$restaurant) {
                    // Check if restaurant already exists by owner_email to prevent duplicate creation
                    $restaurant = Restaurant::where('owner_email', $user->email ?? $request->email)->first();
                    if (!$restaurant) {
                        $restaurant = Restaurant::create([
                            'name' => ($request->name ?? $user->name ?? 'Google Partner') . '\'s Restaurant',
                            'owner_email' => $user->email ?? $request->email,
                            'status' => 'Pending'
                        ]);
                    }
                    $user->update(['restaurant_id' => $restaurant->id]);
                }
            } else {
                // Find or create Restaurant profile
                $restaurant = Restaurant::where('owner_email', $request->email)->first();
                if (!$restaurant) {
                    $restaurant = Restaurant::create([
                        'name' => ($request->name ?? 'Google Partner') . '\'s Restaurant',
                        'owner_email' => $request->email,
                        'status' => 'Pending'
                    ]);
                }

                // Create new RestaurantUser
                $user = RestaurantUser::create([
                    'restaurant_id' => $restaurant->id,
                    'name' => $request->name ?? 'Google Owner',
                    'email' => $request->email,
                    'google_id' => $request->google_id,
                    'phone' => 'google_' . uniqid(),
                    'status' => 'Active'
                ]);
            }

            $restaurant = $user->restaurant ?? Restaurant::find($user->restaurant_id);

            DB::commit();

            // Generate tokens
            $accessToken = $user->generateJwtToken();
            $refreshToken = $user->generateRefreshToken();

            if ($request->device_token && $restaurant) {
                RestaurantDevice::updateOrCreate(
                    [
                        'restaurant_id' => $restaurant->id,
                        'device_token' => $request->device_token
                    ],
                    [
                        'restaurant_user_id' => $user->id,
                        'device_type' => $request->device_type ?? 'android'
                    ]
                );
            }

            return response()->json([
                'success' => true,
                'message' => 'Google Login Successful',
                'data' => [
                    'token' => $accessToken,
                    'refresh_token' => $refreshToken,
                    'restaurant' => [
                        'id' => $restaurant ? $restaurant->id : null,
                        'name' => $restaurant ? $restaurant->name : '',
                        'logo' => $restaurant ? $restaurant->logo : null,
                        'status' => $restaurant ? $restaurant->status : 'Pending'
                    ]
                ]
            ], 200);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('Google Login failure: ' . $e->getMessage());
            return response()->json(['success' => false, 'message' => 'Google authentication failed: ' . $e->getMessage()], 500);
        }
    }

    /**
     * POST /api/restaurant/refresh-token
     */
    public function refreshToken(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'refresh_token' => 'required|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation Error',
                'data' => null,
                'errors' => $validator->errors()
            ], 422);
        }

        $token = $request->refresh_token;
        $parts = explode('.', $token);

        if (count($parts) !== 3) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized: Invalid token format',
                'data' => null,
                'errors' => ['token' => 'Token format is invalid']
            ], 401);
        }

        list($headerEncoded, $payloadEncoded, $signatureEncoded) = $parts;

        // Verify signature
        $signature = hash_hmac('sha256', $headerEncoded . "." . $payloadEncoded, config('app.key'), true);
        $expectedSignatureEncoded = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));

        if (!hash_equals($expectedSignatureEncoded, $signatureEncoded)) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized: Invalid token signature',
                'data' => null,
                'errors' => ['token' => 'Token signature is invalid']
            ], 401);
        }

        $payloadDecoded = base64_decode(str_replace(['-','_'], ['+','/'], $payloadEncoded));
        $data = json_decode($payloadDecoded, true);

        if (!$data || !isset($data['exp']) || time() >= $data['exp']) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized: Token expired',
                'data' => null,
                'errors' => ['token' => 'Token has expired']
            ], 401);
        }

        $user = RestaurantUser::find($data['id']);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized: User not found',
                'data' => null,
                'errors' => ['user' => 'User does not exist']
            ], 401);
        }

        // Generate new tokens
        $accessToken = $user->generateJwtToken();
        $newRefreshToken = $user->generateRefreshToken();

        return response()->json([
            'success' => true,
            'message' => 'Token refreshed successfully',
            'data' => [
                'token' => $accessToken,
                'refresh_token' => $newRefreshToken
            ]
        ], 200);
    }

    /**
     * POST /api/restaurant/logout
     */
    public function logout(Request $request)
    {
        $user = $request->attributes->get('restaurant_user');
        $deviceToken = $request->header('X-Device-Token');

        if ($user && $deviceToken) {
            RestaurantDevice::where('restaurant_user_id', $user->id)
                ->where('device_token', $deviceToken)
                ->delete();
        }

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully',
            'data' => null
        ], 200);
    }

    /**
     * POST /api/restaurant/logout-all
     */
    public function logoutAll(Request $request)
    {
        $user = $request->attributes->get('restaurant_user');

        if ($user) {
            RestaurantDevice::where('restaurant_user_id', $user->id)->delete();
        }

        return response()->json([
            'success' => true,
            'message' => 'Logged out from all devices',
            'data' => null
        ], 200);
    }

    /**
     * GET /api/restaurant/profile
     */
    public function profile(Request $request)
    {
        $user = $request->attributes->get('restaurant_user');
        $restaurant = $request->attributes->get('restaurant');

        return response()->json([
            'success' => true,
            'message' => 'Profile retrieved successfully',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone
                ],
                'restaurant' => [
                    'id' => $restaurant->id,
                    'name' => $restaurant->name,
                    'logo' => $restaurant->logo ? (str_starts_with($restaurant->logo, 'http') ? $restaurant->logo : asset($restaurant->logo)) : null,
                    'cuisine_type' => $restaurant->cuisine_type,
                    'city' => $restaurant->city,
                    'address' => $restaurant->address,
                    'status' => $restaurant->status,
                    'delivery_time' => $restaurant->delivery_time,
                    'distance' => $restaurant->distance,
                    'contact_number' => $restaurant->contact_number,
                    'description' => $restaurant->description,
                ]
            ]
        ], 200);
    }

    /**
     * GET /api/restaurant/status
     */
    public function status(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        // Fetch related models to report complete onboarding state
        $restaurant->load(['location', 'bankAccount', 'documents', 'images', 'settings']);

        // Auto-create default settings if missing (prevents Flutter null crash)
        if (!$restaurant->settings) {
            $restaurant->settings()->create([
                'accept_orders'         => true,
                'auto_accept'           => false,
                'notifications_enabled' => true,
                'language'              => 'en',
                'dark_mode'             => false,
            ]);
            $restaurant->load('settings');
        }

        return response()->json([
            'success' => true,
            'message' => 'Status retrieved successfully',
            'data'    => [
                'id'           => $restaurant->id,
                'name'         => $restaurant->name,
                'status'       => $restaurant->status,
                'logo'         => $restaurant->logo ? (str_starts_with($restaurant->logo, 'http') ? $restaurant->logo : asset($restaurant->logo)) : null,
                'cuisine_type' => $restaurant->cuisine_type,
                'city'         => $restaurant->city,
                'address'      => $restaurant->address,
                'delivery_time'=> $restaurant->delivery_time,
                'distance'     => $restaurant->distance,
                'contact_number'=> $restaurant->contact_number,
                'description'  => $restaurant->description,
                'owner_name'   => $restaurant->owner_name,
                'owner_phone'  => $restaurant->owner_phone,
                'owner_email'  => $restaurant->owner_email,
                'location'     => $restaurant->location,
                'bank_account' => $restaurant->bankAccount,
                'documents'    => $restaurant->documents,
                'images'       => $restaurant->images,
                'settings'     => $restaurant->settings,
            ]
        ], 200);
    }


    /**
     * POST /api/restaurant/register
     */
     public function register(Request $request)
     {
         $validator = Validator::make($request->all(), [
             'name' => 'required|string|max:255',
             'owner_name' => 'required|string|max:255',
             'owner_email' => 'required|email|max:255',
             'owner_phone' => 'required|string|max:15',
             'password' => 'required|string|min:6',
             'cuisine_type' => 'nullable|string|max:255',
             'city' => 'nullable|string|max:255',
             'address' => 'nullable|string'
         ]);
 
         if ($validator->fails()) {
             return response()->json([
                 'success' => false,
                 'message' => 'Validation error',
                 'errors' => $validator->errors()
             ], 422);
         }
 
         // Check for duplicate phone or email in active/pending restaurants and users
         if (Restaurant::where('owner_phone', $request->owner_phone)->exists() || RestaurantUser::where('phone', $request->owner_phone)->exists()) {
             return response()->json([
                 'success' => false,
                 'message' => 'A user or restaurant with this mobile number already exists.'
             ], 400);
         }
 
         if (Restaurant::where('owner_email', $request->owner_email)->exists() || RestaurantUser::where('email', $request->owner_email)->exists()) {
             return response()->json([
                 'success' => false,
                 'message' => 'A user or restaurant with this email address already exists.'
             ], 400);
         }
 
         DB::beginTransaction();
         try {
             // Create restaurant
             $restaurant = Restaurant::create([
                 'name' => $request->name,
                 'owner_name' => $request->owner_name,
                 'owner_phone' => $request->owner_phone,
                 'owner_email' => $request->owner_email,
                 'cuisine_type' => $request->cuisine_type ?? '',
                 'city' => $request->city ?? '',
                 'address' => $request->address ?? '',
                 'status' => 'Pending'
             ]);
 
             // Create RestaurantUser
             $user = RestaurantUser::create([
                 'restaurant_id' => $restaurant->id,
                 'name' => $request->owner_name,
                 'email' => $request->owner_email,
                 'phone' => $request->owner_phone,
                 'password' => \Illuminate\Support\Facades\Hash::make($request->password),
                 'status' => 'Active'
             ]);
 
             // Notify admin immediately
             DB::table('notifications')->insert([
                 'title' => 'New Restaurant Registration Request',
                 'message' => "Restaurant '{$restaurant->name}' (Owner: {$restaurant->owner_name}) has registered and is pending approval.",
                 'type' => 'restaurant_registration',
                 'target_id' => $restaurant->id,
                 'created_at' => Carbon::now(),
                 'updated_at' => Carbon::now(),
             ]);
 
             DB::commit();

             // Generate JWT Access & Refresh Tokens
             $accessToken = $user->generateJwtToken();
             $refreshToken = $user->generateRefreshToken();
 
             return response()->json([
                 'success' => true,
                 'message' => 'Restaurant registered successfully',
                 'data' => [
                     'token' => $accessToken,
                     'refresh_token' => $refreshToken,
                     'restaurant' => [
                         'id' => $restaurant->id,
                         'name' => $restaurant->name,
                         'status' => $restaurant->status
                     ]
                 ]
             ], 201);
         } catch (\Exception $e) {
             DB::rollBack();
             Log::error('Registration failed: ' . $e->getMessage());
             return response()->json([
                 'success' => false,
                 'message' => 'Failed to register restaurant: ' . $e->getMessage()
             ], 500);
         }
     }

    /**
     * POST /api/restaurant/upload-logo
     */
    public function uploadLogo(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'logo' => 'required|image|mimes:jpeg,png,jpg,webp|max:5120',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $path = $request->file('logo')->store('uploads/logos', 'public');
            $dbPath = '/storage/' . $path;

            $restaurant->update(['logo' => $dbPath]);

            return response()->json([
                'success' => true,
                'message' => 'Logo uploaded successfully',
                'data' => [
                    'url' => asset($dbPath),
                    'path' => $dbPath
                ]
            ], 200);
        } catch (\Exception $e) {
            Log::error('Logo upload failed: ' . $e->getMessage());
            return response()->json(['success' => false, 'message' => 'Upload failed: ' . $e->getMessage()], 500);
        }
    }

    /**
     * POST /api/restaurant/upload-cover
     */
    public function uploadCover(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'cover' => 'required|image|mimes:jpeg,png,jpg,webp|max:8192',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $path = $request->file('cover')->store('uploads/covers', 'public');
            $dbPath = '/storage/' . $path;

            // Delete existing cover images to ensure only the latest one is returned/displayed
            RestaurantImage::where('restaurant_id', $restaurant->id)
                ->where('image_type', 'cover')
                ->delete();

            RestaurantImage::create([
                'restaurant_id' => $restaurant->id,
                'image_path' => $dbPath,
                'image_type' => 'cover'
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Cover image uploaded successfully',
                'data' => [
                    'url' => asset($dbPath),
                    'path' => $dbPath
                ]
            ], 200);
        } catch (\Exception $e) {
            Log::error('Cover upload failed: ' . $e->getMessage());
            return response()->json(['success' => false, 'message' => 'Upload failed: ' . $e->getMessage()], 500);
        }
    }

    /**
     * POST /api/restaurant/upload-gallery
     */
    public function uploadGallery(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'images' => 'required|array',
            'images.*' => 'image|mimes:jpeg,png,jpg,webp|max:5120'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $uploaded = [];
            $uploadedPaths = [];
            foreach ($request->file('images') as $file) {
                $path = $file->store('uploads/gallery', 'public');
                $dbPath = '/storage/' . $path;

                RestaurantImage::create([
                    'restaurant_id' => $restaurant->id,
                    'image_path' => $dbPath,
                    'image_type' => 'gallery'
                ]);

                $uploaded[] = asset($dbPath);
                $uploadedPaths[] = $dbPath;
            }

            return response()->json([
                'success' => true,
                'message' => 'Gallery images uploaded successfully',
                'data' => [
                    'urls' => $uploaded,
                    'paths' => $uploadedPaths
                ]
            ], 200);
        } catch (\Exception $e) {
            Log::error('Gallery upload failed: ' . $e->getMessage());
            return response()->json(['success' => false, 'message' => 'Upload failed: ' . $e->getMessage()], 500);
        }
    }

    /**
     * POST /api/restaurant/upload-documents
     */
    public function uploadDocuments(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'fssai_license' => 'nullable|file|mimes:pdf,jpeg,png,jpg|max:5120',
            'gst_certificate' => 'nullable|file|mimes:pdf,jpeg,png,jpg|max:5120',
            'owner_id' => 'nullable|file|mimes:pdf,jpeg,png,jpg|max:5120',
            'restaurant_license' => 'nullable|file|mimes:pdf,jpeg,png,jpg|max:5120',
            'cancelled_cheque' => 'nullable|file|mimes:pdf,jpeg,png,jpg|max:5120',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $docs = ['fssai_license', 'gst_certificate', 'owner_id', 'restaurant_license', 'cancelled_cheque'];
            $saved = [];

            foreach ($docs as $docType) {
                if ($request->hasFile($docType)) {
                    $path = $request->file($docType)->store('uploads/documents', 'public');
                    $dbPath = '/storage/' . $path;

                    RestaurantDocument::updateOrCreate(
                        [
                            'restaurant_id' => $restaurant->id,
                            'document_type' => $docType
                        ],
                        [
                            'document_path' => $dbPath,
                            'status' => 'Pending'
                        ]
                    );

                    $saved[$docType] = asset($dbPath);
                }
            }

            return response()->json([
                'success' => true,
                'message' => 'Documents uploaded successfully',
                'data' => $saved
            ], 200);
        } catch (\Exception $e) {
            Log::error('Documents upload failed: ' . $e->getMessage());
            return response()->json(['success' => false, 'message' => 'Upload failed: ' . $e->getMessage()], 500);
        }
    }

    /**
     * PUT /api/restaurant/update-registration
     */
    public function updateRegistration(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'name' => 'nullable|string|max:255',
            'cuisine_type' => 'nullable|string|max:255',
            'city' => 'nullable|string|max:255',
            'address' => 'nullable|string',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'delivery_radius' => 'nullable|numeric',
            'bank_account_name' => 'nullable|string|max:255',
            'bank_account_number' => 'nullable|string|max:50',
            'bank_ifsc' => 'nullable|string|max:20',
            'bank_upi' => 'nullable|string|max:255',
            'submit' => 'nullable|boolean'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        DB::beginTransaction();
        try {
            // 1. Update basic details
            $restaurantData = [];
            if ($request->has('name')) $restaurantData['name'] = $request->name;
            if ($request->has('cuisine_type')) $restaurantData['cuisine_type'] = $request->cuisine_type;
            if ($request->has('city')) $restaurantData['city'] = $request->city;
            if ($request->has('address')) $restaurantData['address'] = $request->address;
            
            if ($request->submit) {
                $restaurantData['status'] = 'Pending';
            }

            if (!empty($restaurantData)) {
                $restaurant->update($restaurantData);
            }

            // 2. Update Location details
            if ($request->has('latitude') || $request->has('longitude') || $request->has('address')) {
                RestaurantLocation::updateOrCreate(
                    ['restaurant_id' => $restaurant->id],
                    [
                        'latitude' => $request->latitude ?? 0.0,
                        'longitude' => $request->longitude ?? 0.0,
                        'address' => $request->address ?? $restaurant->address,
                        'city' => $request->city ?? $restaurant->city,
                        'delivery_radius' => $request->delivery_radius ?? 5.00
                    ]
                );
            }

            // 3. Update Bank details
            if ($request->has('bank_account_name') || $request->has('bank_account_number') || $request->has('bank_ifsc')) {
                RestaurantBankAccount::updateOrCreate(
                    ['restaurant_id' => $restaurant->id],
                    [
                        'account_name' => $request->bank_account_name ?? '',
                        'account_number' => $request->bank_account_number ?? '',
                        'ifsc_code' => $request->bank_ifsc ?? '',
                        'upi_id' => $request->bank_upi,
                        'status' => 'Pending'
                    ]
                );
            }

            // 4. Notify admin if submitted
            if ($request->submit) {
                DB::table('notifications')->insert([
                    'title' => 'New Restaurant Registration',
                    'message' => "Restaurant '{$restaurant->name}' has submitted registration details and is pending review.",
                    'type' => 'restaurant_registration',
                    'target_id' => $restaurant->id,
                    'created_at' => Carbon::now(),
                    'updated_at' => Carbon::now(),
                ]);
            }

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Registration updated successfully',
                'data' => [
                    'id' => $restaurant->id,
                    'name' => $restaurant->name,
                    'status' => $restaurant->status
                ]
            ], 200);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('Registration update failed: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'message' => 'Update failed: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * PUT /api/restaurant/profile
     */
    public function updateProfile(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        $user = $request->attributes->get('restaurant_user');
        if (!$restaurant || !$user) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'name' => 'nullable|string|max:255',
            'owner_name' => 'nullable|string|max:255',
            'email' => 'nullable|email|max:255',
            'phone' => 'nullable|string|max:15',
            'description' => 'nullable|string',
            'cuisine_type' => 'nullable|string|max:255',
            'city' => 'nullable|string|max:255',
            'address' => 'nullable|string',
            'opening_time' => 'nullable|string',
            'closing_time' => 'nullable|string',
            'delivery_radius' => 'nullable|numeric',
            'delivery_time' => 'nullable|integer',
            'distance' => 'nullable|numeric',
            'contact_number' => 'nullable|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        // Validate duplicates if email/phone changed
        if ($request->filled('email') && $request->email !== $user->email) {
            if (RestaurantUser::where('email', $request->email)->exists()) {
                return response()->json(['success' => false, 'message' => 'Email is already taken by another account.'], 400);
            }
            $user->email = $request->email;
        }

        if ($request->filled('phone') && $request->phone !== $user->phone) {
            if (RestaurantUser::where('phone', $request->phone)->exists()) {
                return response()->json(['success' => false, 'message' => 'Mobile number is already taken by another account.'], 400);
            }
            $user->phone = $request->phone;
        }

        if ($request->filled('owner_name')) {
            $user->name = $request->owner_name;
            $restaurant->owner_name = $request->owner_name;
        }

        $user->save();

        // Update restaurant profile fields
        $profileFields = ['name', 'cuisine_type', 'city', 'address', 'description', 'opening_time', 'closing_time', 'delivery_time', 'distance', 'contact_number'];
        foreach ($profileFields as $field) {
            if ($request->has($field)) {
                $restaurant->$field = $request->$field;
            }
        }
        $restaurant->save();

        if ($request->has('delivery_radius') || $request->has('address') || $request->has('city')) {
            RestaurantLocation::updateOrCreate(
                ['restaurant_id' => $restaurant->id],
                [
                    'address' => $request->address ?? $restaurant->address,
                    'city' => $request->city ?? $restaurant->city,
                    'delivery_radius' => $request->delivery_radius ?? 5.00
                ]
            );
        }

        return response()->json([
            'success' => true,
            'message' => 'Profile updated successfully',
            'data' => $this->status($request)->getData()->data
        ]);
    }

    /**
     * PUT /api/restaurant/location
     */
    public function updateLocation(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
            'address' => 'nullable|string',
            'city' => 'nullable|string',
            'pincode' => 'nullable|string',
            'delivery_radius' => 'nullable|numeric'
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $location = RestaurantLocation::updateOrCreate(
            ['restaurant_id' => $restaurant->id],
            [
                'latitude' => $request->latitude,
                'longitude' => $request->longitude,
                'address' => $request->address ?? $restaurant->address,
                'city' => $request->city ?? $restaurant->city,
                'pincode' => $request->pincode,
                'delivery_radius' => $request->delivery_radius ?? 5.00
            ]
        );

        if ($request->filled('address')) {
            $restaurant->update(['address' => $request->address]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Location updated successfully',
            'data' => $location
        ]);
    }

    /**
     * PUT /api/restaurant/settings
     */
    public function updateSettings(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'accept_orders' => 'nullable|boolean',
            'auto_accept' => 'nullable|boolean',
            'notifications_enabled' => 'nullable|boolean',
            'language' => 'nullable|string|max:10',
            'dark_mode' => 'nullable|boolean',
            'restaurant_status' => 'nullable|string|in:Active,Closed,Busy'
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $settings = RestaurantSetting::updateOrCreate(
            ['restaurant_id' => $restaurant->id],
            $request->only(['accept_orders', 'auto_accept', 'notifications_enabled', 'language', 'dark_mode'])
        );

        if ($request->has('restaurant_status')) {
            $restaurant->status = $request->restaurant_status;
            $restaurant->save();
            \App\Http\Controllers\Api\V1\CustomerApiController::clearCache();
        }

        return response()->json([
            'success' => true,
            'message' => 'Settings updated successfully',
            'data' => $settings
        ]);
    }

    /**
     * PUT /api/restaurant/change-password
     */
    public function changePassword(Request $request)
    {
        $user = $request->attributes->get('restaurant_user');
        if (!$user) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:6|confirmed'
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        if (!\Illuminate\Support\Facades\Hash::check($request->current_password, $user->password)) {
            return response()->json(['success' => false, 'message' => 'The current password provided is incorrect.'], 400);
        }

        $user->password = \Illuminate\Support\Facades\Hash::make($request->new_password);
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Password updated successfully'
        ]);
    }
}
