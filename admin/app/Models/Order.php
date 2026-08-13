<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    const STATUS_PENDING           = 'Pending';
    const STATUS_ACCEPTED          = 'Restaurant Accepted';
    const STATUS_PREPARING         = 'Preparing';
    const STATUS_READY             = 'Ready For Pickup';
    const STATUS_ASSIGNED          = 'Assigned To Driver';
    const STATUS_PICKED_UP         = 'Picked Up';
    const STATUS_ON_THE_WAY        = 'On The Way';
    const STATUS_DELIVERED         = 'Delivered';
    const STATUS_CANCELLED         = 'Cancelled';
    const STATUS_REJECTED          = 'Rejected';
    const STATUS_REFUNDED          = 'Refunded';

    const ACTIVE_STATUSES    = [
        self::STATUS_PENDING, self::STATUS_ACCEPTED, self::STATUS_PREPARING,
        self::STATUS_READY, self::STATUS_ASSIGNED, self::STATUS_PICKED_UP,
        self::STATUS_ON_THE_WAY,
    ];
    const COMPLETED_STATUSES = [self::STATUS_DELIVERED];
    const CANCELLED_STATUSES = [self::STATUS_CANCELLED, self::STATUS_REJECTED, self::STATUS_REFUNDED];

    protected $fillable = [
        'order_code', 'customer_id', 'restaurant_id', 'delivery_partner_id',
        'customer_name', 'restaurant_name', 'delivery_partner_name',
        'amount', 'subtotal', 'status', 'eta',
        'payment_method', 'payment_status',
        'delivery_address', 'delivery_instructions',
        'pickup_otp', 'delivery_otp',
        'coupon_code', 'delivery_tip', 'discount_amount',
        'refund_status', 'refund_reason', 'refund_amount',
        'cancellation_reason',
        'complaint_status', 'complaint_text',
        'city', 'latitude', 'longitude',
    ];

    protected $casts = [
        'amount'          => 'float',
        'subtotal'        => 'float',
        'delivery_tip'    => 'float',
        'discount_amount' => 'float',
        'refund_amount'   => 'float',
        'latitude'        => 'float',
        'longitude'       => 'float',
        'pickup_otp'      => 'string',
        'delivery_otp'    => 'string',
    ];

    public function customer()
    {
        return $this->belongsTo(User::class, 'customer_id');
    }

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function deliveryPartner()
    {
        return $this->belongsTo(DeliveryPartner::class);
    }

    public function rider()
    {
        return $this->belongsTo(DeliveryPartner::class, 'delivery_partner_id');
    }

    public function items()
    {
        return $this->hasMany(OrderItem::class);
    }

    public function statusHistory()
    {
        return $this->hasMany(OrderStatusHistory::class)->orderBy('created_at', 'asc');
    }

    public function isActive(): bool
    {
        return in_array($this->status, self::ACTIVE_STATUSES);
    }

    public function isCancellable(): bool
    {
        return in_array(strtolower(trim($this->status)), ['pending', 'accepted', 'restaurant accepted', 'preparing']);
    }

    public static function getValidTransitions(): array
    {
        return [
            'pending' => ['accepted', 'restaurant accepted', 'preparing', 'rejected', 'cancelled'],
            'restaurant accepted' => ['preparing', 'cancelled', 'rejected'],
            'accepted' => ['preparing', 'cancelled', 'rejected'],
            'preparing' => ['ready for pickup', 'ready', 'assigned to driver', 'assigned', 'cancelled'],
            'ready for pickup' => ['assigned to driver', 'assigned', 'picked up', 'cancelled'],
            'ready' => ['assigned to driver', 'assigned', 'picked up', 'cancelled'],
            'assigned to driver' => ['picked up', 'cancelled', 'on the way', 'out for delivery'],
            'assigned' => ['picked up', 'cancelled', 'on the way', 'out for delivery'],
            'picked up' => ['on the way', 'out for delivery', 'delivered', 'cancelled'],
            'on the way' => ['delivered', 'cancelled', 'refunded'],
            'out for delivery' => ['delivered', 'cancelled', 'refunded'],
            'delivered' => ['refunded'],
            'cancelled' => ['refunded'],
            'rejected' => ['refunded'],
            'refunded' => [],
        ];
    }

    public function canTransitionTo(string $newStatus): bool
    {
        $current = strtolower(trim($this->status));
        $target = strtolower(trim($newStatus));

        if ($current === $target) {
            return true;
        }

        $transitions = self::getValidTransitions();
        $allowed = $transitions[$current] ?? [];

        return in_array($target, $allowed);
    }

    public function transitionTo(string $newStatus, ?string $note = null, string $actor = 'system'): bool
    {
        if (!$this->canTransitionTo($newStatus)) {
            return false;
        }

        $this->status = $newStatus;
        $this->save();

        OrderStatusHistory::create([
            'order_id' => $this->id,
            'status' => $newStatus,
            'note' => $note ?: "Status updated to {$newStatus} by {$actor}",
            'actor' => $actor,
        ]);

        return true;
    }
}

