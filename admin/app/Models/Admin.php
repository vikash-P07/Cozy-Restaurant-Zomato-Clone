<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class Admin extends Authenticatable
{
    use Notifiable;

    protected $table = 'admins';

    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
        'status',
        'last_login_at',
        'login_attempts',
        'locked_until',
        'username',
        'phone',
        'avatar',
        'gender',
        'dob',
        'address',
        'city',
        'state',
        'country',
        'pincode',
        'two_factor_enabled',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'last_login_at' => 'datetime',
        'locked_until'  => 'datetime',
        'password'      => 'hashed',
    ];

    /**
     * Check if this admin account is active.
     */
    public function isActive(): bool
    {
        return $this->status === 'active';
    }

    /**
     * Check if this admin account is currently locked due to too many failed attempts.
     */
    public function isLocked(): bool
    {
        return $this->locked_until && $this->locked_until->isFuture();
    }

    /**
     * Relationship to login histories.
     */
    public function loginHistories()
    {
        return $this->hasMany(AdminLoginHistory::class, 'admin_id');
    }
}
