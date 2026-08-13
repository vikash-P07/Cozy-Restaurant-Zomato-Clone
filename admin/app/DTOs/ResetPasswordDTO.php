<?php

namespace App\DTOs;

class ResetPasswordDTO
{
    public string $phone;
    public string $otp;
    public string $password;

    public function __construct(array $data)
    {
        $this->phone = $data['phone'] ?? $data['email'];
        $this->otp = $data['otp'];
        $this->password = $data['password'];
    }
}
