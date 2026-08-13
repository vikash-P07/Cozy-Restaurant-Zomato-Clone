<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    use HasFactory, Notifiable, SoftDeletes;

    protected $fillable = [
        'name',
        'email',
        'phone',
        'country_code',
        'avatar',
        'profile_photo',
        'role',
        'status',
        'role_id',
        'password',
        'login_provider',
        'google_id',
        'apple_id',
        'is_phone_verified',
        'is_email_verified',
        'otp',
        'otp_expiry',
        'device_token',
        'last_login',
        'rider_status',
        'email_verified_at',
    ];

    protected $hidden = [
        'password',
        'remember_token',
        'otp'
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_phone_verified' => 'boolean',
            'is_email_verified' => 'boolean',
            'otp_expiry' => 'datetime',
            'last_login' => 'datetime',
            'deleted_at' => 'datetime'
        ];
    }

    public function roleRelation()
    {
        return $this->belongsTo(Role::class, 'role_id');
    }

    public function roles()
    {
        return $this->belongsToMany(Role::class, 'role_user');
    }

    public function devices()
    {
        return $this->hasMany(Device::class);
    }

    public function sessions()
    {
        return $this->hasMany(UserSession::class);
    }

    public function auditLogs()
    {
        return $this->hasMany(AuditLog::class);
    }

    public function orders()
    {
        return $this->hasMany(Order::class, 'customer_id');
    }

    public function isAdmin()
    {
        return $this->role === 'admin';
    }

    public function hasPermission($permissionName)
    {
        if ($this->role === 'admin' && !$this->role_id) {
            return true; // Super Admin has all rights
        }
        if (!$this->roleRelation) {
            return false;
        }
        return $this->roleRelation->permissions()->where('name', $permissionName)->exists();
    }

    public function addresses()
    {
        return $this->hasMany(Address::class);
    }

    public function wallet()
    {
        return $this->hasOne(Wallet::class);
    }

    /**
     * Generate custom JWT Access Token.
     */
    public function generateJwtToken(): string
    {
        $header = json_encode(['alg' => 'HS256', 'typ' => 'JWT']);
        $payload = json_encode([
            'id' => (int) $this->id,
            'sub' => (int) $this->id,
            'user_id' => (int) $this->id,
            'email' => $this->email,
            'role' => $this->role ?? 'customer',
            'exp' => time() + (3600 * 24 * 30) // extend to 30 days for mobile app stability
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
            'id' => (int) $this->id,
            'sub' => (int) $this->id,
            'user_id' => (int) $this->id,
            'type' => 'refresh',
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
