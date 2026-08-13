<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CmsLandingContent;
use App\Models\Banner;
use App\Models\Notification;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Log;

class CmsApiController extends Controller
{
    // ==========================================
    // SUB-SECTION 1: LANDING PAGE CONTENT
    // ==========================================

    public function getLanding()
    {
        $sections = CmsLandingContent::all()->pluck('content', 'section');
        return response()->json([
            'status' => 'success',
            'data' => $sections
        ], 200);
    }

    public function updateLanding(Request $request, $section)
    {
        $content = CmsLandingContent::where('section', $section)->first();
        if (!$content) {
            $content = new CmsLandingContent();
            $content->section = $section;
        }

        $content->content = $request->input('content', []);
        $content->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Landing page section updated successfully',
            'data' => $content
        ], 200);
    }

    public function uploadHeroImage(Request $request)
    {
        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $filename = time() . '_' . $file->getClientOriginalName();
            // Store under public/uploads
            $file->move(public_path('uploads'), $filename);
            $url = asset('uploads/' . $filename);

            return response()->json([
                'status' => 'success',
                'url' => $url
            ], 200);
        }

        return response()->json([
            'status' => 'error',
            'message' => 'No image uploaded'
        ], 400);
    }

    // ==========================================
    // SUB-SECTION 2: BANNERS & OFFERS
    // ==========================================

    public function getBanners(Request $request)
    {
        $location = $request->get('location');
        $active = $request->get('active');

        $query = Banner::query();

        if ($location) {
            $query->where('display_location', $location);
        }

        if ($active !== null && $active !== '') {
            $query->where('is_active', filter_var($active, FILTER_VALIDATE_BOOLEAN));
        }

        $banners = $query->orderBy('priority_order', 'asc')->get();

        return response()->json([
            'status' => 'success',
            'data' => $banners
        ], 200);
    }

    public function createBanner(Request $request)
    {
        $request->validate([
            'title' => 'required|string',
            'link_type' => 'required|string',
            'display_location' => 'required|string',
            'start_date' => 'required|date',
            'end_date' => 'required|date',
            'image' => 'required|image'
        ]);

        $imageUrl = '';
        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $filename = time() . '_banner_' . $file->getClientOriginalName();
            $file->move(public_path('uploads'), $filename);
            $imageUrl = asset('uploads/' . $filename);
        }

        $banner = Banner::create([
            'title' => $request->title,
            'image_url' => $imageUrl,
            'link_type' => $request->link_type,
            'link_value' => $request->link_value,
            'display_location' => $request->display_location,
            'start_date' => $request->start_date,
            'end_date' => $request->end_date,
            'is_active' => filter_var($request->get('is_active', true), FILTER_VALIDATE_BOOLEAN),
            'priority_order' => Banner::where('display_location', $request->display_location)->count() + 1
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Banner created successfully',
            'data' => $banner
        ], 201);
    }

    public function updateBanner(Request $request, $id)
    {
        $banner = Banner::findOrFail($id);

        $request->validate([
            'title' => 'required|string',
            'link_type' => 'required|string',
            'display_location' => 'required|string',
            'start_date' => 'required|date',
            'end_date' => 'required|date',
        ]);

        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $filename = time() . '_banner_' . $file->getClientOriginalName();
            $file->move(public_path('uploads'), $filename);
            $banner->image_url = asset('uploads/' . $filename);
        }

        $banner->update([
            'title' => $request->title,
            'link_type' => $request->link_type,
            'link_value' => $request->link_value,
            'display_location' => $request->display_location,
            'start_date' => $request->start_date,
            'end_date' => $request->end_date,
            'is_active' => filter_var($request->get('is_active', $banner->is_active), FILTER_VALIDATE_BOOLEAN)
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Banner updated successfully',
            'data' => $banner
        ], 200);
    }

    public function deleteBanner($id)
    {
        $banner = Banner::findOrFail($id);
        $banner->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Banner deleted successfully'
        ], 200);
    }

    public function toggleBanner($id)
    {
        $banner = Banner::findOrFail($id);
        $banner->is_active = !$banner->is_active;
        $banner->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Banner toggle status updated successfully',
            'data' => $banner
        ], 200);
    }

    public function reorderBanners(Request $request)
    {
        $orders = $request->input('orders', []); // Array of ID values in order
        foreach ($orders as $priority => $id) {
            Banner::where('id', $id)->update(['priority_order' => $priority + 1]);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Banners priority order updated successfully'
        ], 200);
    }

    // ==========================================
    // SUB-SECTION 3: PUSH NOTIFICATIONS
    // ==========================================

    public function sendNotification(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:100',
            'message' => 'required|string|max:150',
            'target_audience' => 'required|string',
        ]);

        // Upload notification image if exists
        $imageUrl = null;
        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $filename = time() . '_notif_' . $file->getClientOriginalName();
            $file->move(public_path('uploads'), $filename);
            $imageUrl = asset('uploads/' . $filename);
        }

        // Mock Recipient Count calculation
        $recipientCount = User::count();
        if ($request->target_audience === 'all_restaurants') {
            $recipientCount = \App\Models\Restaurant::count();
        } elseif ($request->target_audience === 'all_delivery_partners') {
            $recipientCount = \App\Models\DeliveryPartner::count();
        }

        $notification = Notification::create([
            'title' => $request->title,
            'message' => $request->message,
            'image_url' => $imageUrl,
            'target_audience' => $request->target_audience,
            'target_filter' => $request->target_filter,
            'status' => 'queued',
            'sent_count' => $recipientCount,
            'created_by' => 'Super Admin'
        ]);

        \App\Jobs\SendPushNotificationJob::dispatch($notification->id);

        return response()->json([
            'status' => 'success',
            'message' => 'Push notification broadcast queued successfully',
            'data' => $notification
        ], 201);
    }

    public function scheduleNotification(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:100',
            'message' => 'required|string|max:150',
            'target_audience' => 'required|string',
            'scheduled_at' => 'required|date'
        ]);

        $imageUrl = null;
        if ($request->hasFile('image')) {
            $file = $request->file('image');
            $filename = time() . '_notif_' . $file->getClientOriginalName();
            $file->move(public_path('uploads'), $filename);
            $imageUrl = asset('uploads/' . $filename);
        }

        $notification = Notification::create([
            'title' => $request->title,
            'message' => $request->message,
            'image_url' => $imageUrl,
            'target_audience' => $request->target_audience,
            'target_filter' => $request->target_filter,
            'scheduled_at' => $request->scheduled_at,
            'status' => 'scheduled',
            'sent_count' => 0,
            'created_by' => 'Super Admin'
        ]);

        $delay = \Carbon\Carbon::parse($request->scheduled_at);
        \App\Jobs\SendPushNotificationJob::dispatch($notification->id)->delay($delay);

        return response()->json([
            'status' => 'success',
            'message' => 'Push notification scheduled successfully',
            'data' => $notification
        ], 201);
    }

    public function getNotificationsHistory(Request $request)
    {
        $query = Notification::query();

        if ($search = $request->get('search')) {
            $query->where(function($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                  ->orWhere('message', 'like', "%{$search}%");
            });
        }

        if ($status = $request->get('status')) {
            $query->where('status', $status);
        }

        $history = $query->orderBy('created_at', 'desc')->paginate(10);
        return response()->json([
            'status' => 'success',
            'data' => $history
        ], 200);
    }

    public function cancelNotification($id)
    {
        $notif = Notification::findOrFail($id);
        if ($notif->status === 'scheduled') {
            $notif->delete();
            return response()->json([
                'status' => 'success',
                'message' => 'Scheduled notification cancelled successfully'
            ], 200);
        }

        return response()->json([
            'status' => 'error',
            'message' => 'Only scheduled notifications can be cancelled'
        ], 400);
    }

    public function getRestaurants()
    {
        $restaurants = \App\Models\Restaurant::select('id', 'name')->get();
        return response()->json($restaurants);
    }

    public function getCoupons()
    {
        $coupons = \App\Models\Coupon::select('id', 'code')->get();
        return response()->json($coupons);
    }

    public function getUsers()
    {
        $users = \App\Models\User::select('id', 'name', 'email')->get();
        return response()->json($users);
    }
}
