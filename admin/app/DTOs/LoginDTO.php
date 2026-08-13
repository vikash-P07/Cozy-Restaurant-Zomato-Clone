<?php

namespace App\DTOs;

class LoginDTO
{
    public string $emailOrPhone;
    public string $password;
    public array $deviceInfo;

    public function __construct(array $data)
    {
        $this->emailOrPhone = $data['email_or_phone'] ?? $data['email'] ?? $data['phone'];
        $this->password = $data['password'];
        $this->deviceInfo = [
            'device_token' => $data['device_token'] ?? null,
            'platform' => $data['platform'] ?? null,
            'device_id' => $data['device_id'] ?? null,
            'model' => $data['model'] ?? null,
            'os_version' => $data['os_version'] ?? null,
            'app_version' => $data['app_version'] ?? null,
        ];
    }
}
