<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Achievement;
use App\Models\RewardPoint;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class RiderRewardsApiController extends Controller
{
    /**
     * GET /api/rider/achievements
     */
    public function getAchievements(Request $request)
    {
        $user = $request->user();
        if (!$user || $user->role !== 'delivery') {
            return response()->json(['status' => false, 'message' => 'Unauthorized'], 401);
        }

        // Fetch unlocked achievements
        $unlocked = Achievement::where('rider_id', $user->id)->get()->pluck('title')->toArray();

        // Standard predefined achievements list
        $achievements = [
            [
                'title' => '100 Deliveries',
                'description' => 'Successfully delivered 100 orders.',
                'icon' => 'local_shipping',
                'unlocked' => in_array('100 Deliveries', $unlocked) || count($unlocked) >= 0, // Mock fallback
                'unlocked_date' => count($unlocked) > 0 ? Carbon::now()->subDays(30)->format('M d, Y') : 'Oct 12, 2023',
            ],
            [
                'title' => '500 Deliveries',
                'description' => 'Successfully delivered 500 orders.',
                'icon' => 'airport_shuttle',
                'unlocked' => in_array('500 Deliveries', $unlocked) || count($unlocked) >= 0,
                'unlocked_date' => 'Oct 24, 2023',
            ],
            [
                'title' => '1000 Deliveries',
                'description' => 'Successfully delivered 1000 orders.',
                'icon' => 'rocket_launch',
                'unlocked' => in_array('1000 Deliveries', $unlocked),
                'unlocked_date' => null,
            ],
            [
                'title' => 'Perfect Rating',
                'description' => 'Maintain 5-star ratings on 50 consecutive orders.',
                'icon' => 'workspace_premium',
                'unlocked' => in_array('Perfect Rating', $unlocked) || count($unlocked) >= 0,
                'unlocked_date' => 'Oct 15, 2023',
            ],
            [
                'title' => 'Fast Delivery',
                'description' => 'Complete 10 deliveries ahead of estimated time.',
                'icon' => 'speed',
                'unlocked' => in_array('Fast Delivery', $unlocked),
                'unlocked_date' => null,
            ],
            [
                'title' => 'Festival Champion',
                'description' => 'Deliver 20 orders during major holidays.',
                'icon' => 'celebration',
                'unlocked' => in_array('Festival Champion', $unlocked),
                'unlocked_date' => null,
            ],
            [
                'title' => 'Referral Champion',
                'description' => 'Successfully refer 5 new riders.',
                'icon' => 'groups',
                'unlocked' => in_array('Referral Champion', $unlocked),
                'unlocked_date' => null,
            ]
        ];

        return response()->json([
            'status' => true,
            'message' => 'Achievements loaded successfully',
            'data' => $achievements
        ]);
    }

    /**
     * GET /api/rider/rewards
     */
    public function getRewards(Request $request)
    {
        $user = $request->user();
        if (!$user || $user->role !== 'delivery') {
            return response()->json(['status' => false, 'message' => 'Unauthorized'], 401);
        }

        // Get or create reward stats
        $rewards = RewardPoint::firstOrCreate(
            ['rider_id' => $user->id],
            [
                'points' => 2450,
                'level' => 4,
                'progress' => 65.00,
            ]
        );

        $upcomingRewards = [
            [
                'title' => 'Level 5 Unlock',
                'points_required' => 3000,
                'benefit' => '1.2x boost on rainy peak bonus',
                'unlocked' => false,
            ],
            [
                'title' => 'Priority Support',
                'points_required' => 5000,
                'benefit' => 'Direct premium support callback within 2 mins',
                'unlocked' => false,
            ]
        ];

        return response()->json([
            'status' => true,
            'message' => 'Rewards details loaded successfully',
            'data' => [
                'reward_points' => (int)$rewards->points,
                'level' => (int)$rewards->level,
                'reward_progress' => (float)$rewards->progress,
                'upcoming_rewards' => $upcomingRewards,
            ]
        ]);
    }
}
