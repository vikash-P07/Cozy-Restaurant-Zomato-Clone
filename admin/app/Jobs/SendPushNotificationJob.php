<?php

namespace App\Jobs;

use App\Models\Notification;
use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Log;

class SendPushNotificationJob implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    protected $notificationId;

    /**
     * Create a new job instance.
     */
    public function __construct(int $notificationId)
    {
        $this->notificationId = $notificationId;
    }

    /**
     * Execute the job.
     */
    public function handle(): void
    {
        $notification = Notification::find($this->notificationId);

        if (!$notification) {
            Log::warning("Notification Job failed: Notification ID {$this->notificationId} not found.");
            return;
        }

        Log::info("Processing notification dispatch: ID {$notification->id}, Title: {$notification->title}");

        // Perform recipient calculation
        $recipientCount = User::count();
        if ($notification->target_audience === 'all_restaurants') {
            $recipientCount = Restaurant::count();
        } elseif ($notification->target_audience === 'all_delivery_partners') {
            $recipientCount = DeliveryPartner::count();
        }

        // Simulate sending to recipients (FCM, APNS, etc.)
        Log::info("Notification broadcast sent successfully to {$recipientCount} recipients.");

        $notification->status = 'sent';
        $notification->sent_count = $recipientCount;
        $notification->save();
    }
}
