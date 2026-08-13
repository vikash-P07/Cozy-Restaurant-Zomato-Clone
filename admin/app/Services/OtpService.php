<?php

namespace App\Services;

use App\Models\OtpVerification;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Log;
use Exception;

class OtpService
{
    /**
     * Send OTP to Phone or Email.
     */
    public function sendOtp(string $target, string $type = 'email'): string
    {
        $otp = (string)rand(100000, 999999);
        $expiry = now()->utc()->addMinutes(10);

        // Update or create verification code
        OtpVerification::updateOrCreate(
            ['phone' => $target],
            [
                'otp' => $otp,
                'expiry' => $expiry,
                'verified' => false
            ]
        );

        if ($type === 'email') {
            $this->sendEmailOtp($target, $otp);
        } else {
            $this->sendSmsOtp($target, $otp);
        }

        return $otp;
    }

    /**
     * Verify OTP.
     */
    public function verifyOtp(string $target, string $code): bool
    {
        $verification = OtpVerification::where('phone', $target)
            ->where('otp', $code)
            ->where('verified', false)
            ->first();

        if (!$verification) {
            return false;
        }

        $expiryCarbon = \Carbon\Carbon::parse($verification->getRawOriginal('expiry'), 'UTC');
        if (now()->utc()->greaterThan($expiryCarbon)) {
            return false;
        }

        $verification->update(['verified' => true]);
        return true;
    }

    private function sendEmailOtp(string $email, string $otp): void
    {
        try {
            // Log to log file for local debugging
            Log::info("Email OTP for {$email}: {$otp}");

            // Send standard text mail
            Mail::raw("Your COZY Verification OTP Code is: {$otp}. It is valid for 10 minutes.", function ($message) use ($otp, $email) {
                $message->to($email)->subject("COZY Verification OTP");
            });
        } catch (Exception $e) {
            Log::error("Failed to send email OTP: " . $e->getMessage());
        }
    }

    private function sendSmsOtp(string $phone, string $otp): void
    {
        // Log to log file
        Log::info("SMS OTP for {$phone}: {$otp}");

        // Placeholder for real SMS gateway (e.g. Twilio, MSG91)
    }
}
