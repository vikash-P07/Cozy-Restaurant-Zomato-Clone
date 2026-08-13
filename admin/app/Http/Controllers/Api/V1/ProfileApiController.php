<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Services\UploadService;
use App\Traits\ApiResponseFormatter;
use Illuminate\Http\Request;
use Exception;

class ProfileApiController extends Controller
{
    use ApiResponseFormatter;

    private UploadService $uploadService;

    public function __construct(UploadService $uploadService)
    {
        $this->uploadService = $uploadService;
    }

    public function show()
    {
        $user = auth()->user();
        return $this->successResponse(new UserResource($user), 'Profile details retrieved successfully');
    }

    public function update(Request $request)
    {
        $user = auth()->user();

        $validated = $request->validate([
            'name' => 'nullable|string|max:255',
            'email' => 'nullable|email|unique:users,email,' . $user->id,
            'phone' => 'nullable|string|unique:users,phone,' . $user->id,
            'country_code' => 'nullable|string|max:5',
        ]);

        try {
            $user->update(array_filter($validated));
            return $this->successResponse(new UserResource($user), 'Profile updated successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function uploadPhoto(Request $request)
    {
        $request->validate([
            'photo' => 'required|image|max:5120', // Max 5MB
        ]);

        $user = auth()->user();

        try {
            // Delete old photo if exists
            if ($user->profile_photo) {
                $this->uploadService->deleteFile($user->profile_photo);
            }

            $url = $this->uploadService->compressAndUpload($request->file('photo'), 'profiles', 75, $user, 'profile_photo');
            $user->update(['profile_photo' => $url, 'avatar' => $url]);

            return $this->successResponse([
                'profile_photo' => $url,
                'user' => new UserResource($user)
            ], 'Profile photo updated successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }

    public function removePhoto()
    {
        $user = auth()->user();
        try {
            if ($user->profile_photo) {
                $this->uploadService->deleteFile($user->profile_photo);
                $user->update(['profile_photo' => null, 'avatar' => null]);
            }
            return $this->successResponse(new UserResource($user), 'Profile photo removed successfully');
        } catch (Exception $e) {
            return $this->errorResponse($e->getMessage(), 400);
        }
    }
}
