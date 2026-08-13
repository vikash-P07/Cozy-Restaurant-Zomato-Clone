<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class RestaurantUser extends Authenticatable
{
    use HasFactory, Notifiable;

    protected $table = 'restaurant_users';

    protected $fillable = [
        'restaurant_id',
        'name',
        'email',
        'password',
        'google_id',
        'phone',
        'status'
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class, 'restaurant_id');
    }

    public function devices()
    {
        return $this->hasMany(RestaurantDevice::class, 'restaurant_user_id');
    }

    /**
     * Generate custom JWT Access Token.
     */
    public function generateJwtToken(): string
    {
        $header = json_encode(['alg' => 'HS256', 'typ' => 'JWT']);
        $payload = json_encode([
            'id' => $this->id,
            'phone' => $this->phone,
            'role' => 'restaurant',
            'exp' => time() + (3600 * 24 * 7) // 7 days expiration
        ]);

        $base64UrlHeader = $this->base64UrlEncode($header);
        $base64UrlPayload = $this->base64UrlEncode($payload);

        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, config('app.key'), true);
        $base64UrlSignature = $this->base64UrlEncode($signature);

        return $base64UrlHeader . "." . $base64UrlPayload . "." . $base64UrlSignature;
    }

    /**
     * Generate custom JWT Refresh Token.
     */
    public function generateRefreshToken(): string
    {
        $header = json_encode(['alg' => 'HS256', 'typ' => 'JWT']);
        $payload = json_encode([
            'id' => $this->id,
            'type' => 'refresh',
            'role' => 'restaurant',
            'exp' => time() + (3600 * 24 * 30) // 30 days expiration
        ]);

        $base64UrlHeader = $this->base64UrlEncode($header);
        $base64UrlPayload = $this->base64UrlEncode($payload);

        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, config('app.key'), true);
        $base64UrlSignature = $this->base64UrlEncode($signature);

        return $base64UrlHeader . "." . $base64UrlPayload . "." . $base64UrlSignature;
    }

    /**
     * Base64Url Encode helper.
     */
    private function base64UrlEncode($data): string
    {
        return str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($data));
    }
}
