<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Coupon;
use App\Models\Restaurant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PromotionApiController extends Controller
{
    public function storeCoupon(Request $request)
    {
        $request->validate([
            'code' => 'required|string|unique:coupons,code',
            'discount_type' => 'required|in:percent,flat',
            'discount_value' => 'required|numeric|min:0',
            'min_order_value' => 'nullable|numeric|min:0',
            'max_discount_cap' => 'nullable|numeric|min:0',
            'valid_from' => 'required|date',
            'valid_to' => 'required|date|after_or_equal:valid_from',
            'usage_limit' => 'required|integer|min:1'
        ]);

        $coupon = Coupon::create([
            'code' => strtoupper($request->code),
            'discount_type' => $request->discount_type,
            'discount_value' => $request->discount_value,
            'min_order_value' => $request->min_order_value ?: 0.00,
            'max_discount_cap' => $request->max_discount_cap,
            'valid_from' => $request->valid_from,
            'valid_to' => $request->valid_to,
            'usage_limit' => $request->usage_limit,
            'usage_count' => 0,
            'is_active' => true
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Coupon created successfully!',
            'data' => $coupon
        ], 201);
    }

    public function toggleCoupon($id)
    {
        $coupon = Coupon::findOrFail($id);
        $coupon->is_active = !$coupon->is_active;
        $coupon->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Coupon status updated successfully!',
            'is_active' => $coupon->is_active
        ], 200);
    }

    public function storeCampaign(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'reward_amount' => 'required|numeric|min:0'
        ]);

        $id = DB::table('referral_campaigns')->insertGetId([
            'title' => $request->title,
            'reward_amount' => $request->reward_amount,
            'is_active' => true,
            'created_at' => now(),
            'updated_at' => now()
        ]);

        $campaign = DB::table('referral_campaigns')->where('id', $id)->first();

        return response()->json([
            'status' => 'success',
            'message' => 'Referral campaign created successfully!',
            'data' => $campaign
        ], 201);
    }

    public function toggleCampaign($id)
    {
        $campaign = DB::table('referral_campaigns')->where('id', $id)->first();
        if (!$campaign) {
            return response()->json(['status' => 'error', 'message' => 'Campaign not found'], 404);
        }

        $newStatus = !$campaign->is_active;
        DB::table('referral_campaigns')->where('id', $id)->update([
            'is_active' => $newStatus,
            'updated_at' => now()
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Campaign status updated successfully!',
            'is_active' => $newStatus
        ], 200);
    }

    public function addFeatured(Request $request)
    {
        $request->validate([
            'restaurant_id' => 'required|exists:restaurants,id',
            'start_date' => 'nullable|date',
            'end_date' => 'nullable|date|after_or_equal:start_date'
        ]);

        $restaurant = Restaurant::findOrFail($request->restaurant_id);

        // Check if already featured
        $exists = DB::table('featured_restaurants')->where('restaurant_id', $restaurant->id)->exists();
        if ($exists) {
            return response()->json([
                'status' => 'error',
                'message' => 'Restaurant is already added to the Featured list!'
            ], 400);
        }

        // Get max position to append to the end
        $maxPosition = DB::table('featured_restaurants')->max('position') ?? -1;

        $id = DB::table('featured_restaurants')->insertGetId([
            'restaurant_id' => $restaurant->id,
            'restaurant_name' => $restaurant->name,
            'position' => $maxPosition + 1,
            'start_date' => $request->start_date,
            'end_date' => $request->end_date,
            'created_at' => now(),
            'updated_at' => now()
        ]);

        $featured = DB::table('featured_restaurants')->where('id', $id)->first();

        return response()->json([
            'status' => 'success',
            'message' => 'Restaurant added to Featured list successfully!',
            'data' => [
                'id' => $featured->id,
                'name' => $restaurant->name,
                'city' => $restaurant->city,
                'position' => $featured->position + 1,
                'status' => 'LIVE'
            ]
        ], 201);
    }

    public function reorderFeatured(Request $request)
    {
        $request->validate([
            'positions' => 'required|array',
            'positions.*' => 'required|integer' // Array of featured restaurant row IDs in new order
        ]);

        foreach ($request->positions as $index => $id) {
            DB::table('featured_restaurants')
                ->where('id', $id)
                ->update(['position' => $index, 'updated_at' => now()]);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Featured list reordered successfully!'
        ], 200);
    }

    public function removeFeatured($id)
    {
        $featured = DB::table('featured_restaurants')->where('id', $id)->first();
        if (!$featured) {
            return response()->json(['status' => 'error', 'message' => 'Featured entry not found'], 404);
        }

        DB::table('featured_restaurants')->where('id', $id)->delete();

        // Re-align positions
        $all = DB::table('featured_restaurants')->orderBy('position', 'asc')->get();
        foreach ($all as $index => $row) {
            DB::table('featured_restaurants')->where('id', $row->id)->update(['position' => $index]);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Restaurant removed from Featured list successfully!'
        ], 200);
    }
}
