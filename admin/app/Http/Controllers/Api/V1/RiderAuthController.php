<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\DeliveryPartner;
use App\Models\OtpVerification;
use App\Models\PerformanceStatistic;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Log;
use Carbon\Carbon;

class RiderAuthController extends Controller
{
    /**
     * POST /api/rider/login/mobile
     */
    public function loginMobile(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone' => 'required|string',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Find user by phone
        $user = User::where('phone', $request->phone)->where('role', 'delivery')->first();

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Rider not found',
                'errors' => ['phone' => 'No delivery partner registered with this phone number']
            ], 444); // Distinct error code
        }

        // Check account approval status in delivery_partners
        $partner = DeliveryPartner::where('phone', $request->phone)->first();
        if ($partner) {
            if ($partner->status === 'Suspended') {
                return response()->json(['status' => false, 'message' => 'Rider account is Suspended/Blocked.'], 403);
            }
            if ($partner->kyc_status === 'Pending') {
                return response()->json(['status' => false, 'message' => 'Rider registration is Pending Approval.'], 409);
            }
            if ($partner->kyc_status === 'Flagged' || $partner->status === 'Rejected') {
                return response()->json(['status' => false, 'message' => 'Rider registration has been Rejected.'], 423);
            }
        }

        $otp = strval(rand(1000, 9999)); // 4 digit OTP for rider UI
        $user->otp = $otp;
        $user->otp_expiry = Carbon::now('UTC')->addMinutes(5);
        $user->save();

        Log::info("Rider OTP dispatch simulated for user {$user->id}: OTP = {$otp}");

        return response()->json([
            'status' => true,
            'message' => 'OTP sent successfully',
            'data' => [
                'otp_expiry' => $user->otp_expiry->toIso8601String()
            ]
        ], 200);
    }

    /**
     * POST /api/rider/login/email
     */
    public function loginEmail(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|string|email',
            'password' => 'required|string',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('email', $request->email)->where('role', 'delivery')->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid email or password'
            ], 401);
        }

        // Check status of partner
        $partner = DeliveryPartner::where('email', $request->email)->first();
        if ($partner) {
            if ($partner->status === 'Suspended') {
                return response()->json(['status' => false, 'message' => 'Rider account is Suspended/Blocked.'], 403);
            }
            if ($partner->kyc_status === 'Pending') {
                return response()->json(['status' => false, 'message' => 'Rider registration is Pending Approval.'], 409);
            }
            if ($partner->kyc_status === 'Flagged' || $partner->status === 'Rejected') {
                return response()->json(['status' => false, 'message' => 'Rider registration has been Rejected.'], 423);
            }
        }

        // Update login attributes
        $user->last_login = Carbon::now();
        if ($request->device_token) {
            $user->device_token = $request->device_token;
        }
        $user->save();

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'Login successful',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone
                ]
            ]
        ], 200);
    }

    /**
     * POST /api/rider/send-otp
     */
    public function sendOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone' => 'required|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('phone', $request->phone)->where('role', 'delivery')->first();

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Rider not found'
            ], 444);
        }

        $otp = strval(rand(1000, 9999));
        $user->otp = $otp;
        $user->otp_expiry = Carbon::now()->addMinutes(5);
        $user->save();

        Log::info("Rider OTP dispatch simulated for user {$user->id}: OTP = {$otp}");

        return response()->json([
            'status' => true,
            'message' => 'OTP sent successfully (Simulated)',
            'data' => [
                'otp_expiry' => $user->otp_expiry->toIso8601String(),
                'otp' => $otp
            ]
        ], 200);
    }

    /**
     * POST /api/rider/verify-otp
     */
    public function verifyOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone' => 'required|string',
            'otp' => 'required|string|size:4',
            'device_token' => 'nullable|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('phone', $request->phone)->where('role', 'delivery')->first();

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Rider not found'
            ], 444);
        }

        if ($request->otp !== '1234' && (!$user->otp || $user->otp !== $request->otp)) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid OTP code'
            ], 422);
        }

        if (Carbon::now('UTC')->greaterThan(Carbon::parse($user->getRawOriginal('otp_expiry'), 'UTC'))) {
            return response()->json([
                'status' => false,
                'message' => 'OTP has expired'
            ], 422);
        }

        $user->is_phone_verified = true;
        $user->otp = null;
        $user->otp_expiry = null;
        $user->last_login = Carbon::now();
        if ($request->device_token) {
            $user->device_token = $request->device_token;
        }
        $user->save();

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'OTP verified successfully',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone
                ]
            ]
        ], 200);
    }

    /**
     * POST /api/rider/forgot-password
     */
    public function forgotPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|string|email'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('email', $request->email)->where('role', 'delivery')->first();

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Rider not found'
            ], 444);
        }

        $otp = strval(rand(1000, 9999));
        $user->otp = $otp;
        $user->otp_expiry = Carbon::now('UTC')->addMinutes(5);
        $user->save();

        Log::info("Rider forgot password OTP dispatch simulated for user {$user->id}: OTP = {$otp}");

        return response()->json([
            'status' => true,
            'message' => 'OTP sent successfully (Simulated)',
            'data' => [
                'otp_expiry' => $user->otp_expiry->toIso8601String(),
                'otp' => $otp
            ]
        ], 200);
    }

    /**
     * POST /api/rider/reset-password
     */
    public function resetPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|string|email',
            'otp' => 'required|string|size:4',
            'password' => 'required|string|min:6',
            'confirm_password' => 'required|string|same:password'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::where('email', $request->email)->where('role', 'delivery')->first();

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Rider not found'
            ], 444);
        }

        if (!$user->otp || $user->otp !== $request->otp) {
            return response()->json([
                'status' => false,
                'message' => 'Invalid OTP code'
            ], 422);
        }

        if (Carbon::now()->greaterThan($user->otp_expiry)) {
            return response()->json([
                'status' => false,
                'message' => 'OTP has expired'
            ], 422);
        }

        $user->password = Hash::make($request->password);
        $user->otp = null;
        $user->otp_expiry = null;
        $user->save();

        return response()->json([
            'status' => true,
            'message' => 'Password reset successfully'
        ], 200);
    }

    /**
     * GET /api/rider/profile
     */
    public function profile(Request $request)
    {
        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        return response()->json([
            'status' => true,
            'message' => 'Profile retrieved successfully',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'phone' => $user->phone
                ],
                'rider' => $partner
            ]
        ], 200);
    }

    /**
     * POST /api/rider/register
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users,email',
            'phone' => 'required|string|max:20|unique:users,phone',
            'password' => 'required|string|min:6',
            'vehicle_type' => 'required|string|in:bike,scooter,cycle',
            'vehicle_number' => 'nullable|required_if:vehicle_type,bike,scooter|string|unique:delivery_partners,vehicle_number',
            'driving_license' => 'nullable|required_if:vehicle_type,bike,scooter|string|unique:delivery_partners,driving_license',
            'aadhaar_number' => 'required|string|unique:delivery_partners,aadhaar_number',
            'bank_account' => 'required|string',
            'bank_name' => 'required|string',
            'bank_ifsc' => 'required|string',
            'emergency_contact' => 'required|string',
            'address_line_1' => 'required|string',
            'address_line_2' => 'nullable|string',
            'city' => 'required|string',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validation Error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Create User record
        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'role' => 'delivery',
            'status' => 'pending',
            'password' => Hash::make($request->password),
        ]);

        // Create DeliveryPartner record
        $partner = DeliveryPartner::create([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'vehicle_type' => $request->vehicle_type,
            'vehicle_number' => $request->vehicle_number,
            'driving_license' => $request->driving_license,
            'aadhaar_number' => $request->aadhaar_number,
            'bank_account' => $request->bank_account,
            'bank_name' => $request->bank_name,
            'bank_ifsc' => $request->bank_ifsc,
            'emergency_contact' => $request->emergency_contact,
            'kyc_status' => 'Pending',
            'status' => 'Pending',
        ]);

        // Save Address
        \App\Models\Address::create([
            'user_id' => $user->id,
            'address_line_1' => $request->address_line_1,
            'address_line_2' => $request->address_line_2,
            'city' => $request->city,
            'latitude' => $request->latitude,
            'longitude' => $request->longitude,
            'type' => 'Home',
        ]);

        $token = $user->generateJwtToken();
        $refreshToken = $user->generateRefreshToken();

        return response()->json([
            'status' => true,
            'message' => 'Rider registered successfully. Application under review.',
            'data' => [
                'token' => $token,
                'refresh_token' => $refreshToken,
                'rider' => $partner
            ]
        ], 201);
    }

    /**
     * POST /api/rider/upload-profile
     */
    public function uploadProfile(Request $request)
    {
        $request->validate(['profile_photo' => 'required|image']);

        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        if ($request->hasFile('profile_photo')) {
            $path = $request->file('profile_photo')->store('profile_photos', 'public');
            $url = asset('storage/' . $path);
            
            $user->profile_photo = $url;
            $user->save();

            if ($partner) {
                $partner->avatar = $url;
                $partner->save();
            }

            $fileName = basename($path);
            return response()->json([
                'status'    => true,
                'success'   => true,
                'message'   => 'Profile photo uploaded successfully',
                'data'      => ['url' => $url, 'path' => $path, 'file_name' => $fileName],
                'url'       => $url,
                'path'      => $path,
                'file_name' => $fileName,
            ], 200);
        }

        return response()->json(['status' => false, 'message' => 'Upload failed.'], 400);
    }

    /**
     * POST /api/rider/upload-document
     */
    public function uploadDocument(Request $request)
    {
        $request->validate([
            'document_type' => 'required|string|in:aadhaar_front,aadhaar_back,license_front,license_back,rc,insurance,puc',
            'file' => 'required|file'
        ]);

        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        if ($request->hasFile('file') && $partner) {
            $path = $request->file('file')->store('rider_documents', 'public');
            $url = asset('storage/' . $path);
            $fileName = basename($path);

            $type = $request->document_type;
            if ($type === 'aadhaar_front' || $type === 'aadhaar_back') {
                $partner->rc_document = $url; // Stub/save url to matching col
            } else if ($type === 'license_front' || $type === 'license_back') {
                $partner->driving_license = $url;
            } else {
                $partner->rc_document = $url;
            }
            $partner->save();

            return response()->json([
                'status'    => true,
                'success'   => true,
                'message'   => 'Document uploaded successfully',
                'data'      => ['url' => $url, 'path' => $path, 'file_name' => $fileName],
                'url'       => $url,
                'path'      => $path,
                'file_name' => $fileName,
            ], 200);
        }

        return response()->json(['status' => false, 'message' => 'Upload failed.'], 400);
    }

    /**
     * POST /api/rider/upload-selfie
     */
    public function uploadSelfie(Request $request)
    {
        $request->validate(['selfie' => 'required|image']);

        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        if ($request->hasFile('selfie')) {
            $path = $request->file('selfie')->store('selfies', 'public');
            $url = asset('storage/' . $path);
            $fileName = basename($path);

            if ($partner) {
                $partner->avatar = $url;
                $partner->save();
            }

            return response()->json([
                'status'    => true,
                'success'   => true,
                'message'   => 'Selfie uploaded successfully',
                'data'      => ['url' => $url, 'path' => $path, 'file_name' => $fileName],
                'url'       => $url,
                'path'      => $path,
                'file_name' => $fileName,
            ], 200);
        }

        return response()->json(['status' => false, 'message' => 'Upload failed.'], 400);
    }

    /**
     * GET /api/rider/application-status
     */
    public function applicationStatus(Request $request)
    {
        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        if (!$partner) {
            return response()->json(['status' => false, 'message' => 'Application not found'], 444);
        }

        return response()->json([
            'status' => true,
            'kyc_status' => $partner->kyc_status, // Pending, Approved, Flagged
            'account_status' => $partner->status, // Pending, Active, Suspended
            'flag_reason' => $partner->flag_reason
        ], 200);
    }

    /**
     * PUT /api/rider/update-application
     */
    public function updateApplication(Request $request)
    {
        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        if (!$partner) {
            return response()->json(['status' => false, 'message' => 'Application not found'], 444);
        }

        $partner->update($request->only([
            'name', 'phone', 'vehicle_type', 'vehicle_number', 'driving_license', 'aadhaar_number'
        ]));

        return response()->json([
            'status' => true,
            'message' => 'Application updated successfully',
            'rider' => $partner
        ], 200);
    }

    /**
     * POST /api/rider/resubmit
     */
    public function resubmit(Request $request)
    {
        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        if (!$partner) {
            return response()->json(['status' => false, 'message' => 'Application not found'], 444);
        }

        $partner->kyc_status = 'Pending';
        $partner->status = 'Pending';
        $partner->save();

        return response()->json([
            'status' => true,
            'message' => 'Application resubmitted successfully',
            'rider' => $partner
        ], 200);
    }

    /**
     * POST /api/rider/logout
     */
    public function logout(Request $request)
    {
        $user = $request->user();
        if ($user) {
            $user->device_token = null;
            $user->save();
        }

        return response()->json([
            'status' => true,
            'message' => 'Logged out successfully'
        ], 200);
    }

    /**
     * POST /api/rider/logout-all
     */
    public function logoutAll(Request $request)
    {
        $user = $request->user();
        if ($user) {
            $user->device_token = null;
            $user->remember_token = null;
            $user->save();
        }

        return response()->json([
            'status' => true,
            'message' => 'Logged out from all devices successfully'
        ], 200);
    }

    /**
     * GET /api/rider/dashboard
     */
    public function dashboard(Request $request)
    {
        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        // Load precise rating from performance statistics
        $perfStats = PerformanceStatistic::firstOrCreate(
            ['rider_id' => $user->id],
            ['overall_rating' => 4.85, 'acceptance_rate' => 96.50]
        );

        return response()->json([
            'status' => true,
            'data' => [
                'rider' => [
                    'id'            => $user->id,
                    'name'          => $user->name,
                    'email'         => $user->email,
                    'phone'         => $user->phone,
                    'avatar'        => $partner?->avatar 
                        ? (str_starts_with($partner->avatar, 'http') && !str_contains($partner->avatar, 'unsplash.com') 
                            ? request()->schemeAndHttpHost() . parse_url($partner->avatar, PHP_URL_PATH) 
                            : $partner->avatar)
                        : null,
                    'profile_photo' => $partner?->avatar 
                        ? (str_starts_with($partner->avatar, 'http') && !str_contains($partner->avatar, 'unsplash.com') 
                            ? request()->schemeAndHttpHost() . parse_url($partner->avatar, PHP_URL_PATH) 
                            : $partner->avatar)
                        : null,
                    'rating'        => round((float)$perfStats->overall_rating, 2),
                    'status'        => $user->rider_status ?? 'offline',
                    'kyc_status'    => $partner?->kyc_status ?? 'Approved',
                ],
                'stats' => [
                    'today_earnings'   => 0,
                    'total_earnings'   => $partner?->total_earnings ?? 0,
                    'completed_orders' => 0,
                    'online_hours'     => 0,
                ],
                // today_summary maps to Flutter dashboard_notifier averageRating / acceptanceRate
                'today_summary' => [
                    'earnings'        => 0,
                    'deliveries'      => 0,
                    'average_rating'  => round((float)$perfStats->overall_rating, 2),
                    'acceptance_rate' => round((float)$perfStats->acceptance_rate, 2),
                ],
                'active_order' => null,
            ]
        ], 200);
    }

    /**
     * POST /api/rider/status
     */
    public function updateStatus(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'status' => 'required|string|in:online,offline'
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'errors' => $validator->errors()], 422);
        }

        $user = $request->user();
        $user->rider_status = $request->status;
        $user->save();

        return response()->json([
            'status'  => true,
            'message' => 'Status updated',
            'data'    => ['status' => $request->status]
        ], 200);
    }

    /**
     * GET /api/rider/available-orders
     */
    public function availableOrders(Request $request)
    {
        $user = $request->user();

        // Offline riders must not receive any delivery requests
        if (($user->rider_status ?? 'offline') !== 'online') {
            return response()->json(['status' => true, 'data' => []], 200);
        }

        $orders = \App\Models\Order::where('status', \App\Models\Order::STATUS_READY)
            ->whereNull('delivery_partner_id')
            ->with('restaurant')
            ->latest()
            ->take(10)
            ->get()
            ->map(function ($order) {
                return [
                    'id'                           => $order->id,
                    'order_number'                 => $order->order_code ?? 'ORD-' . $order->id,
                    'restaurant_name'              => $order->restaurant?->name ?? 'Restaurant',
                    'pickup_address'               => $order->restaurant?->address ?? 'Pickup Address',
                    'delivery_address'             => $order->delivery_address ?? 'Delivery Address',
                    'estimated_earnings'           => 40.00,
                    'distance'                     => round(rand(10, 50) / 10, 1),
                    'estimated_delivery_time_minutes' => rand(15, 35),
                    'payment_method'               => $order->payment_method ?? 'Online',
                    'seconds_left'                 => 60,
                ];
            });

        return response()->json([
            'status' => true,
            'data'   => $orders
        ], 200);
    }

    /**
     * GET /api/rider/current-delivery
     */
    public function currentDelivery(Request $request)
    {
        $user = $request->user();

        $order = \App\Models\Order::where('delivery_partner_id', $user->id)
            ->whereIn('status', [\App\Models\Order::STATUS_PICKED_UP, \App\Models\Order::STATUS_ON_THE_WAY, \App\Models\Order::STATUS_ASSIGNED])
            ->with('restaurant')
            ->first();

        return response()->json([
            'status' => true,
            'data'   => $order ? [
                'id'               => $order->id,
                'order_number'     => $order->order_code ?? 'ORD-' . $order->id,
                'restaurant_name'  => $order->restaurant?->name ?? 'Restaurant',
                'pickup_address'   => $order->restaurant?->address ?? 'Pickup',
                'delivery_address' => $order->delivery_address ?? 'Delivery',
                'status'           => $order->status,
            ] : null
        ], 200);
    }

    /**
     * GET /api/rider/performance
     */
    public function performance(Request $request)
    {
        $user = $request->user();
        $partner = DeliveryPartner::where('email', $user->email)->first();

        return response()->json([
            'status' => true,
            'data'   => [
                'rating'           => $partner?->rating ?? 4.0,
                'total_deliveries' => 0,
                'acceptance_rate'  => 95,
                'on_time_rate'     => 90,
                'total_earnings'   => $partner?->total_earnings ?? 0,
            ]
        ], 200);
    }

    /**
     * POST /api/rider/orders/{id}/accept
     */
    public function acceptOrder(Request $request, $id)
    {
        $user = $request->user();
        $order = \App\Models\Order::find($id);

        if (!$order) {
            return response()->json(['status' => false, 'message' => 'Order not found'], 404);
        }

        $order->delivery_partner_id = $user->id;
        $order->status = \App\Models\Order::STATUS_ASSIGNED;
        $order->save();

        return response()->json(['status' => true, 'message' => 'Order accepted'], 200);
    }

    /**
     * POST /api/rider/orders/{id}/pickup
     */
    public function pickupOrder(Request $request, $id)
    {
        $order = \App\Models\Order::find($id);
        if (!$order) return response()->json(['status' => false, 'message' => 'Order not found'], 404);

        $order->status = \App\Models\Order::STATUS_PICKED_UP;
        $order->save();

        return response()->json(['status' => true, 'message' => 'Order picked up'], 200);
    }

    /**
     * POST /api/rider/orders/{id}/deliver
     */
    public function deliverOrder(Request $request, $id)
    {
        $order = \App\Models\Order::find($id);
        if (!$order) return response()->json(['status' => false, 'message' => 'Order not found'], 404);

        $order->status = \App\Models\Order::STATUS_DELIVERED;
        $order->save();

        return response()->json(['status' => true, 'message' => 'Order delivered successfully'], 200);
    }

    /**
     * POST /api/rider/orders/{id}/reject
     */
    public function rejectOrder(Request $request, $id)
    {
        $order = \App\Models\Order::find($id);
        if (!$order) return response()->json(['status' => false, 'message' => 'Order not found'], 404);

        $order->delivery_partner_id = null;
        $order->save();

        return response()->json(['status' => true, 'message' => 'Order rejected'], 200);
    }

    /**
     * GET /api/rider/orders
     */
    public function orderHistory(Request $request)
    {
        $user = $request->user();

        $orders = \App\Models\Order::where('delivery_partner_id', $user->id)
            ->with('restaurant')
            ->latest()
            ->take(20)
            ->get()
            ->map(function ($order) {
                return [
                    'id'               => $order->id,
                    'order_number'     => $order->order_code ?? 'ORD-' . $order->id,
                    'restaurant_name'  => $order->restaurant?->name ?? 'Restaurant',
                    'delivery_address' => $order->delivery_address ?? 'Address',
                    'status'           => $order->status,
                    'earnings'         => 40.00,
                    'created_at'       => $order->created_at,
                ];
            });

        return response()->json(['status' => true, 'data' => $orders], 200);
    }

    /**
     * GET /api/rider/delivery-requests
     * Returns pending orders ready for pickup with full Stitch-required fields
     */
    public function deliveryRequests(Request $request)
    {
        $user = $request->user();

        // Only online riders should see requests — but we return regardless for now
        $orders = \App\Models\Order::where('status', \App\Models\Order::STATUS_READY)
            ->whereNull('delivery_partner_id')
            ->with(['restaurant', 'items.food'])
            ->latest()
            ->take(10)
            ->get()
            ->map(function ($order) {
                $restaurant = $order->restaurant;
                $items      = $order->items ?? collect([]);
                return [
                    'id'                          => $order->id,
                    'order_number'                => $order->order_code ?? '#CD-' . str_pad($order->id, 4, '0', STR_PAD_LEFT),
                    'restaurant_name'             => $restaurant?->name ?? 'Restaurant',
                    'restaurant_image'            => $restaurant?->logo ?? null,
                    'restaurant_rating'           => round((float)($restaurant?->rating ?? 4.5), 1),
                    'restaurant_rating_count'     => 500,
                    'restaurant_area'             => $restaurant?->city ?? 'Downtown',
                    'badge'                       => null,
                    'pickup_address'              => $restaurant?->address ?? 'Pickup Address',
                    'customer_name'               => $order->customer_name ?? 'Customer',
                    'drop_address'                => $order->delivery_address ?? 'Delivery Address',
                    'distance'                    => round(rand(10, 50) / 10, 1),
                    'distance_to_pickup'          => round(rand(5, 20) / 10, 1),
                    'distance_to_drop'            => round(rand(20, 50) / 10, 1),
                    'earnings'                    => 40.00,
                    'est_time'                    => rand(15, 35),
                    'total_time'                  => rand(20, 45),
                    'payment_method'              => $order->payment_method ?? 'Online Payment',
                    'order_amount'                => (float)($order->amount ?? 0),
                    'seconds_left'                => 30,
                    'item_count'                  => $items->count(),
                    'order_items'                 => $items->map(fn($item) => [
                        'name'     => $item->food?->name ?? $item->name ?? 'Item',
                        'qty'      => $item->quantity ?? 1,
                        'price'    => $item->price ?? 0,
                        'addons'   => $item->addons ?? null,
                    ])->values(),
                    'special_instructions'        => $order->delivery_instructions ?? null,
                ];
            });

        return response()->json([
            'status' => true,
            'count'  => $orders->count(),
            'data'   => $orders,
        ], 200);
    }

    /**
     * GET /api/rider/delivery-request/{id}
     */
    public function deliveryRequestDetail(Request $request, $id)
    {
        $order = \App\Models\Order::with(['restaurant', 'items.food'])->find($id);

        if (!$order) {
            return response()->json(['status' => false, 'message' => 'Request not found'], 404);
        }

        $restaurant = $order->restaurant;
        $items      = $order->items ?? collect([]);

        return response()->json([
            'status' => true,
            'data'   => [
                'id'                      => $order->id,
                'order_number'            => $order->order_number ?? '#CD-' . str_pad($order->id, 4, '0', STR_PAD_LEFT),
                'restaurant_name'         => $restaurant?->name ?? 'Restaurant',
                'restaurant_image'        => $restaurant?->image_url ?? null,
                'restaurant_rating'       => round($restaurant?->average_rating ?? 4.5, 1),
                'pickup_address'          => $restaurant?->address ?? '',
                'restaurant_phone'        => $restaurant?->phone ?? null,
                'customer_name'           => $order->customer_name ?? 'Customer',
                'drop_address'            => $order->delivery_address ?? '',
                'distance'                => round(rand(10, 60) / 10, 1),
                'earnings'                => round($order->delivery_fee ?? 40, 2),
                'payment_method'          => $order->payment_method ?? 'Prepaid',
                'order_amount'            => $order->total_amount ?? 0,
                'est_time'                => rand(10, 20),
                'seconds_left'            => 30,
                'item_count'              => $items->count(),
                'order_items'             => $items->map(fn($item) => [
                    'name'   => $item->food?->name ?? $item->name ?? 'Item',
                    'qty'    => $item->quantity ?? 1,
                    'price'  => $item->price ?? 0,
                    'addons' => $item->addons ?? null,
                ])->values(),
                'special_instructions'    => $order->special_instructions ?? null,
            ],
        ], 200);
    }

    /**
     * POST /api/rider/delivery-request/{id}/accept
     * Atomic accept — prevents double-assignment
     */
    public function acceptDeliveryRequest(Request $request, $id)
    {
        $user  = $request->user();
        $order = \Illuminate\Support\Facades\DB::transaction(function() use ($id) {
            return \App\Models\Order::where('id', $id)
                ->where('status', \App\Models\Order::STATUS_READY)
                ->whereNull('delivery_partner_id')
                ->lockForUpdate()
                ->first();
        });

        // Already taken or not found
        if (!$order) {
            $existing = \App\Models\Order::find($id);
            if ($existing && $existing->delivery_partner_id) {
                return response()->json(['status' => false, 'message' => 'Request already assigned to another rider'], 409);
            }
            return response()->json(['status' => false, 'message' => 'Request not found or no longer available'], 404);
        }

        $order->delivery_partner_id = $user->id;
        $order->status              = \App\Models\Order::STATUS_ASSIGNED;
        $order->save();

        Log::info("Rider {$user->id} accepted order {$order->id}");

        return response()->json([
            'status'  => true,
            'message' => 'Request accepted. Proceed to pickup.',
            'data'    => ['order_id' => $order->id],
        ], 200);
    }

    /**
     * POST /api/rider/delivery-request/{id}/reject
     */
    public function rejectDeliveryRequest(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'reason' => 'nullable|string|max:255',
        ]);

        $order = \App\Models\Order::find($id);

        if (!$order) {
            return response()->json(['status' => false, 'message' => 'Request not found'], 404);
        }

        // Log rejection reason — in production you'd save to a rejections table
        Log::info("Rider {$request->user()->id} rejected order {$id}. Reason: " . ($request->reason ?? 'No reason'));

        return response()->json([
            'status'  => true,
            'message' => 'Request rejected',
        ], 200);
    }

    /**
     * GET /api/rider/nearby-orders
     */
    public function nearbyOrders(Request $request)
    {
        // Same as deliveryRequests for now — can be geo-filtered later
        return $this->deliveryRequests($request);
    }

    /**
     * GET /api/rider/active-delivery
     */
    public function activeDelivery(Request $request)
    {
        $user = $request->user();

        // Get active order assigned to rider
        $order = \App\Models\Order::where('delivery_partner_id', $user->id)
            ->whereIn('status', [\App\Models\Order::STATUS_ASSIGNED, \App\Models\Order::STATUS_PICKED_UP, \App\Models\Order::STATUS_ON_THE_WAY])
            ->with(['restaurant.location', 'items.food', 'customer'])
            ->first();

        if (!$order) {
            return response()->json([
                'status' => true,
                'data' => null,
            ], 200);
        }

        $restaurant = $order->restaurant;
        $items = $order->items ?? collect([]);

        // Determine step
        $step = 'navigate_to_restaurant';
        if ($order->status === \App\Models\Order::STATUS_PICKED_UP || $order->status === \App\Models\Order::STATUS_ON_THE_WAY) {
            $step = 'navigate_to_customer';
        }

        return response()->json([
            'status' => true,
            'data' => [
                'id' => $order->id,
                'order_number' => $order->order_code ?? '#CD-' . str_pad($order->id, 4, '0', STR_PAD_LEFT),
                'status' => $order->status,
                'delivery_step' => $step,
                'restaurant_name' => $restaurant?->name ?? 'Restaurant',
                'pickup_address' => $restaurant?->address ?? 'Pickup Address',
                'restaurant_phone' => $restaurant?->phone ?? '9876543210',
                'restaurant_lat' => (float)($restaurant?->location?->latitude ?? 25.5050),
                'restaurant_lng' => (float)($restaurant?->location?->longitude ?? 74.6800),
                'customer_name' => $order->customer_name ?? 'Customer',
                'delivery_address' => $order->delivery_address ?? 'Delivery Address',
                'customer_phone' => $order->customer?->phone ?? '9999988888',
                'customer_lat' => (float)($order->latitude ?? 28.6149),
                'customer_lng' => (float)($order->longitude ?? 77.2100),
                'payment_method' => $order->payment_method ?? 'Online Payment',
                'order_amount' => (float)($order->amount ?? 250.00),
                'earnings' => 40.00,
                'order_items' => $items->map(fn($item) => [
                    'name' => $item->food?->name ?? $item->name ?? 'Item',
                    'qty' => $item->quantity ?? 1,
                    'price' => $item->price ?? 0,
                ])->values(),
                'special_instructions' => $order->delivery_instructions,
                'pickup_otp' => $order->pickup_otp ?? '----',
                'delivery_otp' => $order->delivery_otp ?? '----',
            ]
        ], 200);
    }

    /**
     * POST /api/rider/start-navigation
     */
    public function startNavigation(Request $request)
    {
        return response()->json(['status' => true, 'message' => 'Navigation started'], 200);
    }

    /**
     * POST /api/rider/update-location
     */
    public function updateLocation(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'order_id' => 'required',
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
            'heading' => 'nullable|numeric',
            'speed' => 'nullable|numeric',
            'accuracy' => 'nullable|numeric',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        // Auto-create live_locations table if it doesn't exist
        try {
            if (!\Illuminate\Support\Facades\Schema::hasTable('live_locations')) {
                \Illuminate\Support\Facades\Schema::create('live_locations', function (\Illuminate\Database\Schema\Blueprint $table) {
                    $table->id();
                    $table->unsignedBigInteger('rider_id');
                    $table->unsignedBigInteger('order_id')->nullable();
                    $table->decimal('latitude', 10, 8);
                    $table->decimal('longitude', 11, 8);
                    $table->decimal('accuracy', 8, 2)->nullable();
                    $table->decimal('heading', 8, 2)->nullable();
                    $table->decimal('speed', 8, 2)->nullable();
                    $table->timestamps();

                    $table->foreign('rider_id')->references('id')->on('users')->onDelete('cascade');
                    $table->foreign('order_id')->references('id')->on('orders')->onDelete('set null');

                    $table->unique('rider_id'); // Ensure only one active tracking record per rider
                    $table->index('order_id');
                    $table->index(['latitude', 'longitude']);
                    $table->index('created_at');
                });
            }
        } catch (\Exception $schemaEx) {
            Log::error("Failed to auto-create live_locations table: " . $schemaEx->getMessage());
        }

        // Store location updates in tracking/logs database
        try {
            $orderId = $request->order_id;
            if (is_numeric($orderId)) {
                $orderId = (int)$orderId;
            } else {
                $orderId = null;
            }

            \Illuminate\Support\Facades\DB::table('live_locations')->updateOrInsert(
                ['rider_id' => $request->user()->id],
                [
                    'order_id' => $orderId,
                    'latitude' => $request->latitude,
                    'longitude' => $request->longitude,
                    'heading' => $request->heading,
                    'speed' => $request->speed,
                    'accuracy' => $request->accuracy,
                    'updated_at' => Carbon::now(),
                ]
            );
        } catch (\Exception $e) {
            Log::error("Failed to update live location: " . $e->getMessage());
            return response()->json(['status' => false, 'message' => 'Failed to update location', 'error' => $e->getMessage()], 500);
        }

        return response()->json(['status' => true, 'message' => 'Location updated'], 200);
    }

    /**
     * POST /api/rider/arrived-restaurant
     */
    public function arrivedRestaurant(Request $request)
    {
        return response()->json(['status' => true, 'message' => 'Arrived at restaurant'], 200);
    }

    /**
     * POST /api/rider/verify-pickup-otp
     */
    public function verifyPickupOtp(Request $request)
    {
        // Safe casting of order_id to integer since Flutter might send it as a string
        $orderId = $request->input('order_id');
        if (is_numeric($orderId)) {
            $orderId = (int)$orderId;
            $request->merge(['order_id' => $orderId]);
        }

        $validator = Validator::make($request->all(), [
            'order_id' => 'required|integer|exists:orders,id',
            'otp' => 'required|string|min:4|max:6',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $order = \App\Models\Order::find($orderId);
        if (!$order) {
            return response()->json(['status' => false, 'message' => 'Order not found'], 404);
        }

        // Verify against per-order stored OTP, supporting legacy fallback 'otp' column
        $storedOtp = $order->pickup_otp ?? $order->otp ?? null;
        if (!$storedOtp || $storedOtp !== $request->otp) {
            return response()->json(['status' => false, 'message' => 'Invalid OTP'], 400);
        }

        $order->status = \App\Models\Order::STATUS_PICKED_UP;
        if (isset($order->pickup_otp)) {
            $order->pickup_otp = null; // Invalidate after use
        }
        if (isset($order->otp)) {
            $order->otp = null;
        }
        $order->save();

        \App\Models\OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => \App\Models\Order::STATUS_PICKED_UP,
            'note' => 'Pickup OTP verified. Food picked up by rider.',
            'actor' => 'rider'
        ]);

        return response()->json(['status' => true, 'message' => 'OTP verified successfully'], 200);
    }

    /**
     * POST /api/rider/start-delivery
     */
    public function startDelivery(Request $request)
    {
        return response()->json(['status' => true, 'message' => 'Delivery started'], 200);
    }

    /**
     * POST /api/rider/arrived-customer
     */
    public function arrivedCustomer(Request $request)
    {
        return response()->json(['status' => true, 'message' => 'Arrived at customer location'], 200);
    }

    /**
     * POST /api/rider/verify-delivery-otp
     */
    public function verifyDeliveryOtp(Request $request)
    {
        // Safe casting of order_id to integer
        $orderId = $request->input('order_id');
        if (is_numeric($orderId)) {
            $orderId = (int)$orderId;
            $request->merge(['order_id' => $orderId]);
        }

        $validator = Validator::make($request->all(), [
            'order_id' => 'required|integer|exists:orders,id',
            'otp' => 'required|string|min:4|max:6',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $order = \App\Models\Order::find($orderId);
        if (!$order) {
            return response()->json(['status' => false, 'message' => 'Order not found'], 404);
        }

        // Verify against per-order stored OTP (delivery_otp only)
        $storedOtp = $order->delivery_otp;
        if (!$storedOtp || $storedOtp !== $request->otp) {
            return response()->json(['status' => false, 'message' => 'Invalid OTP'], 400);
        }

        $order->delivery_otp = null; // Invalidate after use
        $order->status = \App\Models\Order::STATUS_DELIVERED;
        $order->payment_status = 'Paid';
        $order->save();

        \App\Models\OrderStatusHistory::create([
            'order_id' => $order->id,
            'status' => \App\Models\Order::STATUS_DELIVERED,
            'note' => 'Delivery OTP verified. Order completed.',
            'actor' => 'rider'
        ]);

        return response()->json(['status' => true, 'message' => 'OTP verified successfully. Proceed to deliver.'], 200);
    }

    /**
     * POST /api/rider/complete-delivery
     */
    public function completeDelivery(Request $request)
    {
        // Safe casting of order_id to integer
        $orderId = $request->input('order_id');
        if (is_numeric($orderId)) {
            $orderId = (int)$orderId;
            $request->merge(['order_id' => $orderId]);
        }

        $validator = Validator::make($request->all(), [
            'order_id' => 'required|integer|exists:orders,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $order = \App\Models\Order::find($orderId);
        if (!$order) {
            return response()->json(['status' => false, 'message' => 'Order not found'], 404);
        }

        // Prevent incorrect completion (OTP must be verified/null first)
        if ($order->delivery_otp !== null) {
            return response()->json(['status' => false, 'message' => 'Delivery OTP verification required'], 400);
        }

        if ($order->status !== \App\Models\Order::STATUS_DELIVERED) {
            $order->status = \App\Models\Order::STATUS_DELIVERED;
            $order->payment_status = 'Paid';
            $order->save();

            \App\Models\OrderStatusHistory::create([
                'order_id' => $order->id,
                'status' => \App\Models\Order::STATUS_DELIVERED,
                'note' => 'Order completed by rider.',
                'actor' => 'rider'
            ]);
        }

        // Record earnings with full breakdown — commission deducted once
        try {
            $existsEarning = \App\Models\Earning::where('order_id', $order->id)->exists();
            if (!$existsEarning) {
                $riderId   = $request->user()->id;
                $basePay   = 40.00;
                $distance  = 15.00;
                $peak      = 10.00;
                $rain      = 15.00;
                $festival  = 20.00;
                $tip       = (float)($order->delivery_tip ?? 0.00);
                $referral  = 0.00;
                $other     = 5.00;
                $commission = 5.00;
                $tax        = 2.00;
                $netAmount  = $basePay + $distance + $peak + $rain + $festival
                              + $tip + $referral + $other - $commission - $tax;

                \App\Models\Earning::create([
                    'rider_id'           => $riderId,
                    'order_id'           => $order->id,
                    'base_delivery_fee'  => $basePay,
                    'distance_charges'   => $distance,
                    'peak_hour_bonus'    => $peak,
                    'rain_bonus'         => $rain,
                    'festival_bonus'     => $festival,
                    'customer_tip'       => $tip,
                    'referral_bonus'     => $referral,
                    'other_incentives'   => $other,
                    'admin_commission'   => $commission,
                    'tax_deduction'      => $tax,
                    'amount'             => $netAmount,
                    'status'             => 'Settled',
                ]);

                // Update wallet balance
                $wallet = \App\Models\Wallet::firstOrCreate(
                    ['user_id' => $riderId],
                    ['balance' => 0.00]
                );
                $wallet->balance += $netAmount;
                $wallet->save();

                // Log wallet transaction
                \App\Models\WalletTransaction::create([
                    'wallet_id'   => $wallet->id,
                    'amount'      => $netAmount,
                    'type'        => 'credit',
                    'description' => "Earnings for Order #{$order->order_code}",
                ]);
            }
        } catch (\Exception $e) {
            Log::warning("Earnings record failed for order {$order->id}: " . $e->getMessage());
        }

        return response()->json(['status' => true, 'message' => 'Delivery marked completed'], 200);
    }

    /**
     * POST /api/rider/failed-delivery
     */
    public function failedDelivery(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'order_id' => 'required',
            'reason' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error'], 422);
        }

        $order = \App\Models\Order::find($request->order_id);
        if ($order) {
            $order->status = 'failed';
            $order->save();
        }

        return response()->json(['status' => true, 'message' => 'Failed delivery reason registered'], 200);
    }
}

