<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Wallet extends Model
{
    protected $fillable = ['user_id', 'balance'];

    protected $casts = [
        'balance' => 'float'
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function transactions()
    {
        return $this->hasMany(WalletTransaction::class);
    }

    public function credit(float $amount, string $description = 'Wallet Credit'): bool
    {
        if ($amount <= 0) {
            return false;
        }

        return \Illuminate\Support\Facades\DB::transaction(function () use ($amount, $description) {
            $this->balance += $amount;
            $this->save();

            WalletTransaction::create([
                'wallet_id'   => $this->id,
                'amount'      => $amount,
                'type'        => 'credit',
                'description' => $description,
            ]);

            return true;
        });
    }

    public function debit(float $amount, string $description = 'Wallet Debit'): bool
    {
        if ($amount <= 0) {
            return false;
        }

        return \Illuminate\Support\Facades\DB::transaction(function () use ($amount, $description) {
            if ($this->balance < $amount) {
                throw new \Exception('Insufficient wallet balance');
            }

            $this->balance -= $amount;
            $this->save();

            WalletTransaction::create([
                'wallet_id'   => $this->id,
                'amount'      => $amount,
                'type'        => 'debit',
                'description' => $description,
            ]);

            return true;
        });
    }
}
