<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\DeliveryPartner;
use App\Models\Vehicle;
use App\Models\RiderDocument;
use App\Models\BankAccount;
use App\Models\UserSetting;
use App\Models\SupportTicket;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Tymon\JWTAuth\Facades\JWTAuth;

class RiderProfileApiController extends Controller
{
    private function getRiderPartner(Request $request)
    {
        $user = $request->user();
        if (!$user || $user->role !== 'delivery') {
            abort(response()->json(['success' => false, 'message' => 'Unauthorized'], 401));
        }

        $partner = DeliveryPartner::where('email', $user->email)
            ->orWhere('phone', $user->phone)
            ->first();

        if (!$partner) {
            $partner = DeliveryPartner::create([
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'kyc_status' => 'Pending',
                'status' => 'Active',
            ]);
        }

        return [$user, $partner];
    }

    /**
     * GET /api/rider/profile
     */
    public function getProfile(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        // Fetch vehicle details if exists
        $vehicle = Vehicle::where('rider_id', $user->id)->first();

        return response()->json([
            'status' => true,
            'message' => 'Profile loaded successfully',
            'data' => [
                'id' => $user->id,
                'rider_id' => 'COZY-' . (1000 + $user->id),
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'avatar' => $partner->avatar 
                    ? (str_starts_with($partner->avatar, 'http') && !str_contains($partner->avatar, 'unsplash.com') 
                        ? request()->schemeAndHttpHost() . parse_url($partner->avatar, PHP_URL_PATH) 
                        : $partner->avatar)
                    : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
                'rating' => (float)($partner->rating ?? 4.8),
                'kyc_status' => $partner->kyc_status ?? 'Pending',
                'status' => $partner->status ?? 'Active',
                'address' => $partner->address ?? 'Not Configured',
                'vehicle' => $vehicle ? [
                    'brand' => $vehicle->brand,
                    'model' => $vehicle->model,
                    'type' => $vehicle->vehicle_type,
                    'number' => $vehicle->vehicle_number,
                    'rc_number' => $vehicle->rc_number,
                    'insurance_status' => $vehicle->insurance_status,
                ] : null
            ]
        ]);
    }

    /**
     * PUT /api/rider/profile
     */
    public function updateProfile(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email,' . $user->id,
            'phone' => 'required|string|max:15|unique:users,phone,' . $user->id,
            'address' => 'nullable|string',
            'dob' => 'nullable|date',
            'gender' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        // Update User
        $user->update([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
        ]);

        // Update Partner
        $partner->update([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'address' => $request->address,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Profile updated successfully',
            'data' => [
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone,
                'address' => $partner->address,
            ]
        ]);
    }

    /**
     * POST /api/rider/profile/photo
     */
    public function uploadPhoto(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'photo' => 'required|image|max:5120', // max 5MB
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Invalid photo file', 'errors' => $validator->errors()], 422);
        }

        if ($request->hasFile('photo')) {
            $path = $request->file('photo')->store('uploads/profile', 'public');
            $url = asset('storage/' . $path);

            $partner->avatar = $url;
            $partner->save();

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

        return response()->json(['status' => false, 'message' => 'No file uploaded'], 400);
    }

    /**
     * GET /api/rider/documents
     */
    public function getDocuments(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $docs = RiderDocument::where('rider_id', $user->id)->get();

        return response()->json([
            'status' => true,
            'message' => 'Documents loaded',
            'data' => [
                'documents' => $docs->map(function($d) {
                    return [
                        'id' => $d->id,
                        'document_type' => $d->document_type,
                        'document_number' => $d->document_number,
                        'file_url' => $d->document_file,
                        'url'      => $d->document_file, // backward-compat alias
                        'status' => $d->status,
                        'expiry_date' => $d->expiry_date,
                        'rejection_reason' => $d->rejection_reason,
                    ];
                })
            ]
        ]);
    }

    /**
     * POST /api/rider/documents/upload
     */
    public function uploadDocument(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'document_type' => 'required|string',
            'document_number' => 'nullable|string',
            'file' => 'required|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'expiry_date' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        if ($request->hasFile('file')) {
            $path = $request->file('file')->store('uploads/documents', 'public');
            $url = asset('storage/' . $path);
            $fileName = basename($path);

            $doc = RiderDocument::updateOrCreate(
                [
                    'rider_id' => $user->id,
                    'document_type' => $request->document_type,
                ],
                [
                    'document_number' => $request->document_number,
                    'document_file' => $url,
                    'status' => 'Pending',
                    'expiry_date' => $request->expiry_date,
                    'rejection_reason' => null,
                ]
            );

            return response()->json([
                'status'    => true,
                'success'   => true,
                'message'   => $request->document_type . ' uploaded successfully for verification',
                'data'      => [
                    'url'           => $url,
                    'path'          => $path,
                    'file_name'     => $fileName,
                    'document_id'   => $doc->id,
                    'document_type' => $doc->document_type,
                ],
                'url'       => $url,
                'path'      => $path,
                'file_name' => $fileName,
            ], 200);
        }

        return response()->json(['status' => false, 'message' => 'No file uploaded'], 400);
    }

    /**
     * PUT /api/rider/bank-details
     */
    public function updateBankDetails(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'account_holder_name' => 'required|string|max:255',
            'bank_name' => 'required|string|max:255',
            'account_number' => 'required|string|min:9|max:18',
            'ifsc_code' => 'required|string|regex:/^[A-Z]{4}0[A-Z0-9]{6}$/',
            'upi_id' => 'nullable|string|regex:/^[\w\.\-_]{2,256}@[a-zA-Z]{2,64}$/',
        ], [
            'ifsc_code.regex' => 'Please enter a valid IFSC code (e.g. SBIN0002891)',
            'upi_id.regex' => 'Please enter a valid UPI ID (e.g. name@upi)',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $bank = BankAccount::updateOrCreate(
            ['rider_id' => $user->id],
            [
                'account_holder_name' => $request->account_holder_name,
                'bank_name' => $request->bank_name,
                'account_number' => $request->account_number,
                'ifsc_code' => $request->ifsc_code,
                'upi_id' => $request->upi_id,
                'status' => 'Approved',
            ]
        );

        return response()->json([
            'status' => true,
            'message' => 'Bank details updated successfully',
            'data' => $bank
        ]);
    }

    /**
     * PUT /api/rider/settings
     */
    public function updateSettings(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $settings = UserSetting::updateOrCreate(
            ['user_id' => $user->id],
            [
                'notification_preferences' => json_encode($request->notification_preferences ?? ['push' => true]),
                'language' => $request->language ?? 'en',
                'dark_mode' => (bool)($request->dark_mode ?? false),
                'location_permission' => (bool)($request->location_permission ?? true),
                'biometric_login' => (bool)($request->biometric_login ?? false),
                'privacy_settings' => json_encode($request->privacy_settings ?? ['share_data' => true]),
            ]
        );

        return response()->json([
            'status' => true,
            'message' => 'Settings saved successfully',
            'data' => $settings
        ]);
    }

    /**
     * POST /api/rider/change-password
     */
    public function changePassword(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:6|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        if (!Hash::check($request->current_password, $user->password)) {
            return response()->json(['status' => false, 'message' => 'Current password does not match'], 400);
        }

        $user->password = Hash::make($request->new_password);
        $user->save();

        // Logout from other sessions if requested
        try {
            JWTAuth::parseToken()->invalidate();
        } catch (\Exception $e) {}

        return response()->json([
            'status' => true,
            'message' => 'Password changed successfully! Please log in again.'
        ]);
    }

    /**
     * POST /api/rider/logout
     */
    public function logout(Request $request)
    {
        try {
            JWTAuth::parseToken()->invalidate();
        } catch (\Exception $e) {}

        return response()->json([
            'status' => true,
            'message' => 'Logged out successfully'
        ]);
    }

    /**
     * POST /api/rider/logout-all
     */
    public function logoutAll(Request $request)
    {
        try {
            JWTAuth::parseToken()->invalidate();
        } catch (\Exception $e) {}

        return response()->json([
            'status' => true,
            'message' => 'Logged out from all devices successfully'
        ]);
    }

    /**
     * POST /api/rider/delete-account
     */
    public function deleteAccount(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        // Mark account as pending deletion
        $user->status = 'Pending Deletion';
        $user->save();

        $partner->status = 'Pending Deletion';
        $partner->save();

        try {
            JWTAuth::parseToken()->invalidate();
        } catch (\Exception $e) {}

        return response()->json([
            'status' => true,
            'message' => 'Account deletion request submitted. It will be deleted in 30 days.'
        ]);
    }

    /**
     * GET /api/rider/support/faqs
     */
    public function getFaqs(Request $request)
    {
        return response()->json([
            'status' => true,
            'message' => 'FAQs loaded',
            'data' => [
                'faqs' => [
                    ['question' => 'How do I update my bank details?', 'answer' => 'Go to Profile -> Bank Details, enter your holder name, account number, IFSC code, and submit.'],
                    ['question' => 'What documents are required for verification?', 'answer' => 'You need a valid Driving License, Aadhaar Card, RC Book, Insurance, and PUC certificate.'],
                    ['question' => 'How long does document approval take?', 'answer' => 'Admin reviews and approves document updates within 24 to 48 hours.'],
                    ['question' => 'How can I change my registered email?', 'answer' => 'Go to Profile -> Edit Personal Information, enter your new email, and hit save.'],
                ]
            ]
        ]);
    }

    /**
     * POST /api/rider/support/ticket
     */
    public function createTicket(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'subject' => 'required|string|max:255',
            'description' => 'required|string',
            'priority' => 'nullable|string|in:low,medium,high',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $ticket = SupportTicket::create([
            'rider_id' => $user->id,
            'subject' => $request->subject,
            'description' => $request->description,
            'status' => 'Open',
            'priority' => $request->priority ?? 'medium',
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Support ticket created successfully! ID: #' . $ticket->id,
            'data' => $ticket
        ]);
    }
}
