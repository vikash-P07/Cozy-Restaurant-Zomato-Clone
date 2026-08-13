<?php

namespace App\DTOs;

class RegisterDTO
{
    public string $name;
    public string $email;
    public string $phone;
    public string $password;
    public ?string $countryCode;

    public function __construct(array $data)
    {
        $this->name = $data['name'];
        $this->email = $data['email'];
        $this->phone = $data['phone'];
        $this->password = $data['password'];
        $this->countryCode = $data['country_code'] ?? null;
    }

    public function toArray(): array
    {
        return [
            'name' => $this->name,
            'email' => $this->email,
            'phone' => $this->phone,
            'password' => $this->password,
            'country_code' => $this->countryCode,
        ];
    }
}
