<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Review;
use App\Models\ReviewReply;
use App\Models\ReviewReport;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class RestaurantReviewsApiController extends Controller
{
    private function getRestaurant(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            abort(response()->json(['success' => false, 'message' => 'Unauthorized'], 401));
        }
        return $restaurant;
    }

    private function formatPhotoUrls($photos): array
    {
        if (is_string($photos)) {
            $photos = json_decode($photos, true) ?? ($photos ? [$photos] : []);
        }
        if (!is_array($photos)) {
            return [];
        }
        return array_values(array_map(function($p) {
            if (empty($p)) return '';
            if (str_starts_with($p, 'http://') || str_starts_with($p, 'https://')) {
                return $p;
            }
            $cleanPath = ltrim($p, '/');
            if (!str_starts_with($cleanPath, 'storage/')) {
                $cleanPath = 'storage/' . $cleanPath;
            }
            return asset($cleanPath);
        }, array_filter($photos)));
    }

    /**
     * GET /api/restaurant/reviews
     */
    public function index(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;

        $query = Review::with(['customer', 'order', 'reply'])
            ->where('restaurant_id', $restaurantId);

        // Filters
        if ($request->filled('rating')) {
            $query->where('rating', '>=', (float)$request->rating);
        }

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $query->whereBetween('created_at', [
                Carbon::parse($request->start_date)->startOfDay(),
                Carbon::parse($request->end_date)->endOfDay()
            ]);
        }

        if ($request->boolean('photo_reviews')) {
            $query->whereNotNull('photos')->where('photos', '!=', '[]')->where('photos', '!=', '');
        }

        if ($request->filled('replied')) {
            $replied = $request->boolean('replied');
            if ($replied) {
                $query->has('reply');
            } else {
                $query->doesntHave('reply');
            }
        }

        $limit = $request->query('limit', 15);
        $reviews = $query->orderBy('created_at', 'desc')->paginate($limit);

        return response()->json([
            'success' => true,
            'message' => 'Reviews loaded successfully',
            'data' => [
                'items' => collect($reviews->items())->map(function($review) {
                    return [
                        'id' => $review->id,
                        'customer_name' => $review->customer->name ?? 'Guest User',
                        'customer_photo' => $review->customer->profile_photo ? (str_starts_with($review->customer->profile_photo, 'http') ? $review->customer->profile_photo : asset($review->customer->profile_photo)) : null,
                        'order_id' => $review->order_id,
                        'order_code' => $review->order->order_code ?? '',
                        'order_date' => $review->order ? $review->order->created_at->toDateString() : '',
                        'rating' => $review->rating,
                        'food_rating' => $review->food_rating,
                        'delivery_rating' => $review->delivery_rating,
                        'packaging_rating' => $review->packaging_rating,
                        'comment' => $review->comment,
                        'photos' => $this->formatPhotoUrls($review->photos),
                        'reply' => $review->reply ? [
                            'id' => $review->reply->id,
                            'reply' => $review->reply->reply,
                            'created_at' => $review->reply->created_at ? $review->reply->created_at->toDateTimeString() : now()->toDateTimeString()
                        ] : null,
                        'created_at' => $review->created_at->toDateTimeString()
                    ];
                }),
                'total' => $reviews->total(),
                'current_page' => $reviews->currentPage(),
                'last_page' => $reviews->lastPage()
            ]
        ]);
    }

    /**
     * GET /api/restaurant/reviews/{id}
     */
    public function show(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $review = Review::with(['customer', 'order', 'reply'])
            ->where('restaurant_id', $restaurant->id)
            ->findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => 'Review detail loaded',
            'data' => [
                'id' => $review->id,
                'customer' => [
                    'id' => $review->customer->id ?? 0,
                    'name' => $review->customer->name ?? 'Guest User',
                    'photo' => $review->customer->profile_photo ? (str_starts_with($review->customer->profile_photo, 'http') ? $review->customer->profile_photo : asset($review->customer->profile_photo)) : null
                ],
                'order' => [
                    'id' => $review->order_id,
                    'order_code' => $review->order->order_code ?? '',
                    'amount' => $review->order ? (float)$review->order->amount : 0.0,
                    'created_at' => $review->order ? $review->order->created_at->toDateTimeString() : '',
                    'items' => [] // can load items if order relation is complex
                ],
                'rating' => $review->rating,
                'food_rating' => $review->food_rating,
                'delivery_rating' => $review->delivery_rating,
                'packaging_rating' => $review->packaging_rating,
                'comment' => $review->comment,
                'photos' => $this->formatPhotoUrls($review->photos),
                'reply' => $review->reply ? [
                    'id' => $review->reply->id,
                    'reply' => $review->reply->reply,
                    'created_at' => $review->reply->created_at ? $review->reply->created_at->toDateTimeString() : now()->toDateTimeString()
                ] : null,
                'created_at' => $review->created_at->toDateTimeString()
            ]
        ]);
    }

    /**
     * POST /api/restaurant/reviews/{id}/reply
     */
    public function reply(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $review = Review::where('restaurant_id', $restaurant->id)->findOrFail($id);

        $validator = Validator::make($request->all(), [
            'reply' => 'required|string|max:1000'
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        // Check if reply already exists
        $existing = ReviewReply::where('review_id', $review->id)->first();
        if ($existing) {
            // Edit is allowed if within 24 hours (configurable time)
            $createdAt = $existing->created_at ? \Illuminate\Support\Carbon::parse($existing->created_at) : now()->subDays(2);
            if ($createdAt->diffInHours(now()) < 24) {
                $existing->update(['reply' => $request->reply]);
                return response()->json([
                    'success' => true,
                    'message' => 'Reply updated successfully',
                    'data' => $existing
                ]);
            } else {
                return response()->json(['success' => false, 'message' => 'Restaurant can reply only once and edit window has expired.'], 400);
            }
        }

        $reply = ReviewReply::create([
            'review_id' => $review->id,
            'restaurant_id' => $restaurant->id,
            'reply' => $request->reply
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Reply submitted successfully',
            'data' => $reply
        ], 201);
    }

    /**
     * POST /api/restaurant/reviews/{id}/report
     */
    public function report(Request $request, $id)
    {
        $restaurant = $this->getRestaurant($request);
        $review = Review::where('restaurant_id', $restaurant->id)->findOrFail($id);

        $validator = Validator::make($request->all(), [
            'reason' => 'required|string|max:500'
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation error', 'errors' => $validator->errors()], 422);
        }

        $report = ReviewReport::updateOrCreate(
            [
                'review_id' => $review->id,
                'restaurant_id' => $restaurant->id
            ],
            [
                'reason' => $request->reason,
                'status' => 'Pending'
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'Review reported to administrator successfully',
            'data' => $report
        ], 201);
    }

    /**
     * GET /api/restaurant/reviews/analytics
     */
    public function analytics(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;

        $reviews = Review::where('restaurant_id', $restaurantId)->get();

        $totalReviews = $reviews->count();
        $overallRating = $totalReviews > 0 ? $reviews->avg('rating') : 0.0;

        $foodRating = $totalReviews > 0 ? $reviews->avg('food_rating') : 0.0;
        $deliveryRating = $totalReviews > 0 ? $reviews->avg('delivery_rating') : 0.0;
        $packagingRating = $totalReviews > 0 ? $reviews->avg('packaging_rating') : 0.0;

        // Rating distribution count
        $distribution = [
            '5' => $reviews->where('rating', '>=', 4.5)->count(),
            '4' => $reviews->where('rating', '>=', 3.5)->where('rating', '<', 4.5)->count(),
            '3' => $reviews->where('rating', '>=', 2.5)->where('rating', '<', 3.5)->count(),
            '2' => $reviews->where('rating', '>=', 1.5)->where('rating', '<', 2.5)->count(),
            '1' => $reviews->where('rating', '<', 1.5)->count(),
        ];

        return response()->json([
            'success' => true,
            'message' => 'Reviews analytics loaded successfully',
            'data' => [
                'overall_rating' => round($overallRating, 1),
                'total_reviews' => $totalReviews,
                'food_rating' => round($foodRating, 1),
                'delivery_rating' => round($deliveryRating, 1),
                'packaging_rating' => round($packagingRating, 1),
                'distribution' => $distribution,
                'positive_count' => $reviews->where('rating', '>=', 4.0)->count(),
                'negative_count' => $reviews->where('rating', '<', 3.0)->count()
            ]
        ]);
    }
}
