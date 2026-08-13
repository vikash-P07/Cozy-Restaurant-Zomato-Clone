<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'phone' => $this->phone,
            'country_code' => $this->country_code,
            'avatar' => $this->avatar,
            'profile_photo' => $this->profile_photo,
            'role' => $this->role,
            'status' => $this->status,
            'is_phone_verified' => (bool)$this->is_phone_verified,
            'is_email_verified' => (bool)$this->is_email_verified,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
