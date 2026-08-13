<?php

namespace App\Http\Controllers;

use App\Models\Coupon;
use App\Models\Restaurant;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class PromotionController extends Controller
{
    public function coupons(Request $request)
    {
        $coupons = Coupon::all()->map(function($c) {
            return [
                'id' => $c->id,
                'code' => $c->code,
                'type' => $c->discount_type == 'percent' ? '%' : 'Flat',
                'value' => (float)$c->discount_value,
                'min_order' => (float)$c->min_order_value,
                'start_date' => $c->valid_from ? $c->valid_from->toDateString() : '',
                'end_date' => $c->valid_to ? $c->valid_to->toDateString() : '',
                'usage' => $c->usage_count,
                'limit' => $c->usage_limit,
                'status' => $c->is_active && (!$c->valid_to || $c->valid_to->isFuture() || $c->valid_to->isToday()) ? 'Active' : 'Expired'
            ];
        });

        $activeCount = Coupon::where('is_active', true)->where('valid_to', '>=', now()->toDateString())->count();
        $totalRedemptions = Coupon::sum('usage_count');
        $expiringSoon = Coupon::where('is_active', true)->where('valid_to', '<=', now()->addDays(7)->toDateString())->where('valid_to', '>=', now()->toDateString())->count();

        $restaurants = Restaurant::orderBy('name', 'asc')->get();

        return view('promotions.coupons', compact('coupons', 'activeCount', 'totalRedemptions', 'expiringSoon', 'restaurants'));
    }

    public function referrals(Request $request)
    {
        $campaigns = \Illuminate\Support\Facades\DB::table('referral_campaigns')->get()->map(function($c) {
            $successCount = \Illuminate\Support\Facades\DB::table('referrals')
                ->where('campaign_id', $c->id)
                ->where('status', 'Successful')
                ->count();

            $totalPayout = \Illuminate\Support\Facades\DB::table('referrals')
                ->where('campaign_id', $c->id)
                ->sum('payout_amount');

            return [
                'id' => $c->id,
                'title' => $c->title,
                'reward_amount' => (float)$c->reward_amount,
                'success_count' => $successCount,
                'total_payout' => (float)$totalPayout,
                'status' => $c->is_active ? 'Active' : 'Inactive'
            ];
        });

        return view('promotions.referrals', compact('campaigns'));
    }

    public function featured(Request $request)
    {
        $featuredRestaurants = \Illuminate\Support\Facades\DB::table('featured_restaurants')
            ->orderBy('position', 'asc')
            ->get()
            ->map(function($res) {
                // Find matching restaurant model for additional city metadata
                $resModel = Restaurant::find($res->restaurant_id);
                return [
                    'id' => $res->id,
                    'position' => $res->position + 1,
                    'name' => $res->restaurant_name,
                    'city' => $resModel ? $resModel->city : 'Mumbai',
                    'status' => (!$res->end_date || \Carbon\Carbon::parse($res->end_date)->isFuture()) ? 'LIVE' : 'EXPIRED'
                ];
            });

        $restaurants = Restaurant::where('status', 'Active')->orderBy('name', 'asc')->get();

        return view('promotions.featured', compact('featuredRestaurants', 'restaurants'));
    }
}
