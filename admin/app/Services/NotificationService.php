<?php

namespace App\Services;

use App\Models\Notification;
use App\Models\Device;
use App\Models\User;
use App\Models\UserSession;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Exception;

class NotificationService
{
    /**
     * Send notification to a specific user.
     */
    public function sendToUser(User $user, string $title, string $message, array $data = []): Notification
    {
        // 1. Save in database
        $notification = Notification::create([
            'title' => $title,
            'message' => $message,
            'target_audience' => 'user',
            'target_filter' => (string)$user->id,
            'status' => 'sent',
            'sent_count' => 1,
        ]);

        // 2. Dispatch FCM Push to user active devices
        $deviceTokens = Device::where('user_id', $user->id)
            ->where('is_active', true)
            ->pluck('device_token')
            ->toArray();

        if (!empty($deviceTokens)) {
            $this->sendPushNotification($deviceTokens, $title, $message, $data);
        }

        return $notification;
    }

    /**
     * Send push notifications via FCM.
     */
    public function sendPushNotification(array $tokens, string $title, string $body, array $data = []): bool
    {
        Log::info("Sending FCM Push Notification", [
            'tokens' => $tokens,
            'title' => $title,
            'body' => $body,
            'data' => $data,
        ]);

        // Firebase Cloud Messaging HTTP v1 API placeholder
        try {
            $fcmUrl = 'https://fcm.googleapis.com/fcm/send';
            $serverKey = config('services.firebase.server_key');

            if (empty($serverKey)) {
                return false;
            }

            $response = Http::withHeaders([
                'Authorization' => 'key=' . $serverKey,
                'Content-Type' => 'application/json',
            ])->post($fcmUrl, [
                'registration_ids' => $tokens,
                'notification' => [
                    'title' => $title,
                    'body' => $body,
                    'sound' => 'default',
                ],
                'data' => $data,
            ]);

            return $response->successful();
        } catch (Exception $e) {
            Log::error('FCM Push Notification error', ['error' => $e->getMessage()]);
            return false;
        }
    }
}
