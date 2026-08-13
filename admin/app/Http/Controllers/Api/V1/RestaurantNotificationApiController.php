<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class RestaurantNotificationApiController extends Controller
{
    private function getRestaurant($request)
    {
        $user = auth('restaurant_jwt')->user();
        if ($user && isset($user->restaurant_id)) {
            return \App\Models\Restaurant::find($user->restaurant_id);
        }
        return \App\Models\Restaurant::first();
    }

    /**
     * GET /api/restaurant/notifications
     */
    public function index(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant ? $restaurant->id : 1;

        $type = $request->query('type');
        $status = $request->query('status'); // read, unread
        $priority = $request->query('priority'); // high

        $query = DB::table('notifications')
            ->where(function ($q) use ($restaurantId) {
                $q->where('restaurant_id', $restaurantId)
                  ->orWhereNull('restaurant_id');
            });

        if ($type && $type !== 'All') {
            $query->where('type', strtolower(str_replace(' ', '_', $type)));
        }

        if ($priority === 'high') {
            $query->where('priority', 'high');
        }

        $readNotificationIds = DB::table('notification_reads')
            ->where('restaurant_id', $restaurantId)
            ->pluck('notification_id')
            ->toArray();

        $notifications = $query->orderBy('created_at', 'desc')->get()->map(function ($n) use ($readNotificationIds) {
            $n->is_read = in_array($n->id, $readNotificationIds);
            return $n;
        });

        if ($status === 'unread') {
            $notifications = $notifications->where('is_read', false)->values();
        } elseif ($status === 'read') {
            $notifications = $notifications->where('is_read', true)->values();
        }

        return response()->json([
            'success' => true,
            'message' => 'Notifications retrieved successfully',
            'data' => [
                'notifications' => $notifications,
                'unread_count' => $notifications->where('is_read', false)->count()
            ]
        ]);
    }

    /**
     * GET /api/restaurant/notifications/unread-count
     */
    public function unreadCount(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant ? $restaurant->id : 1;

        $readIds = DB::table('notification_reads')
            ->where('restaurant_id', $restaurantId)
            ->pluck('notification_id')
            ->toArray();

        $count = DB::table('notifications')
            ->where(function ($q) use ($restaurantId) {
                $q->where('restaurant_id', $restaurantId)
                  ->orWhereNull('restaurant_id');
            })
            ->whereNotIn('id', $readIds)
            ->count();

        return response()->json([
            'success' => true,
            'data' => [
                'unread_count' => $count
            ]
        ]);
    }

    /**
     * GET /api/restaurant/notifications/{id}
     */
    public function show(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant ? $restaurant->id : 1;

        $notification = DB::table('notifications')->where('id', $id)->first();
        if (!$notification) {
            return response()->json(['success' => false, 'message' => 'Notification not found'], 404);
        }

        // Auto mark read
        DB::table('notification_reads')->updateOrInsert(
            ['notification_id' => $id, 'restaurant_id' => $restaurantId],
            ['read_at' => Carbon::now(), 'updated_at' => Carbon::now()]
        );

        $notification->is_read = true;

        return response()->json([
            'success' => true,
            'data' => $notification
        ]);
    }

    /**
     * PUT /api/restaurant/notifications/{id}/read
     */
    public function markAsRead(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant ? $restaurant->id : 1;

        DB::table('notification_reads')->updateOrInsert(
            ['notification_id' => $id, 'restaurant_id' => $restaurantId],
            ['read_at' => Carbon::now(), 'updated_at' => Carbon::now()]
        );

        return response()->json([
            'success' => true,
            'message' => 'Notification marked as read'
        ]);
    }

    /**
     * PUT /api/restaurant/notifications/read-all
     */
    public function markAllAsRead(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant ? $restaurant->id : 1;

        $notificationIds = DB::table('notifications')
            ->where(function ($q) use ($restaurantId) {
                $q->where('restaurant_id', $restaurantId)
                  ->orWhereNull('restaurant_id');
            })
            ->pluck('id');

        foreach ($notificationIds as $nid) {
            DB::table('notification_reads')->updateOrInsert(
                ['notification_id' => $nid, 'restaurant_id' => $restaurantId],
                ['read_at' => Carbon::now(), 'updated_at' => Carbon::now()]
            );
        }

        return response()->json([
            'success' => true,
            'message' => 'All notifications marked as read'
        ]);
    }

    /**
     * DELETE /api/restaurant/notifications/{id}
     */
    public function destroy(Request $request, $id)
    {
        DB::table('notifications')->where('id', $id)->delete();
        return response()->json([
            'success' => true,
            'message' => 'Notification deleted successfully'
        ]);
    }
}
