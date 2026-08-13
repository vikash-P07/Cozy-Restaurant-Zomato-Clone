<?php

namespace App\Jobs;

use App\Models\Notification;
use App\Models\User;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;

class SendPushNotification implements ShouldQueue
{
    use Queueable;

    protected $notificationId;

    public function __construct($notificationId)
    {
        $this->notificationId = $notificationId;
    }

    public function handle(): void
    {
        $notification = Notification::find($this->notificationId);
        if (!$notification) {
            return;
        }

        Log::info("Queue Job starting: Sending push notification '{$notification->title}' to audience '{$notification->target_audience}'");

        // Simulate FCM loop latency
        usleep(500000); // 500ms

        $notification->status = 'sent';
        $notification->save();

        Log::info("Queue Job completed: Notification '{$notification->title}' successfully sent.");
    }
}
