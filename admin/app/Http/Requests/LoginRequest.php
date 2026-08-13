<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class LoginRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'email_or_phone' => 'nullable|string',
            'email' => 'nullable|string',
            'phone' => 'nullable|string',
            'password' => 'required|string',
            'device_token' => 'nullable|string',
            'platform' => 'nullable|string|in:ios,android,web',
            'device_id' => 'nullable|string',
            'model' => 'nullable|string',
            'os_version' => 'nullable|string',
            'app_version' => 'nullable|string',
        ];
    }

    public function withValidator($validator)
    {
        $validator->after(function ($validator) {
            if (!$this->filled('email_or_phone') && !$this->filled('email') && !$this->filled('phone')) {
                $validator->errors()->add('email_or_phone', 'The email or phone field is required.');
            }
        });
    }

}
