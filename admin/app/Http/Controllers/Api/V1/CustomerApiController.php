<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Restaurant;
use App\Models\Food;
use App\Models\Wallet;
use App\Models\User;
use App\Models\Coupon;
use App\Models\Banner;
use App\Models\FoodCategory;
use App\Services\OrderService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

class CustomerApiController extends Controller
{
    protected $orderService;

    public function __construct(OrderService $orderService)
    {
        $this->orderService = $orderService;
    }

    /**
     * Helper to remember cache safely, falling back to query on Cache/Redis failure.
     */
    private function safeCacheRemember($key, $ttl, $callback)
    {
        try {
            return Cache::remember($key, $ttl, $callback);
        } catch (\Exception $e) {
            Log::warning("Cache driver failed for key {$key}: " . $e->getMessage());
            return $callback();
        }
    }

    /**
     * Helper to clear specific keys.
     */
    public static function clearCache()
    {
        try {
            Cache::forget('customer_restaurants');
            Cache::forget('customer_featured_restaurants');
            Cache::forget('customer_recommended_restaurants');
            Cache::forget('customer_trending_foods');
            Cache::forget('customer_offers');
            Cache::forget('customer_banners');
            Cache::forget('customer_popular_brands');
            Cache::forget('customer_categories_all');
            Cache::forget('customer_home_api');
        } catch (\Exception $e) {
            Log::warning("Failed to clear customer cache: " . $e->getMessage());
        }
    }

    public function restaurants(Request $request)
    {
        $restaurants = $this->safeCacheRemember('customer_restaurants', 3600, function() {
            return Restaurant::with('images')->select(['id', 'name', 'logo', 'cuisine_type', 'city', 'rating', 'status'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->get()
                ->map(function($r) {
                    return $this->mapRestaurant($r);
                })
                ->all();
        });

        return response()->json([
            'status' => 'success',
            'data' => $restaurants
        ], 200);
    }

    public function categories(Request $request)
    {
        $categories = $this->safeCacheRemember('customer_categories_all', 3600, function() {
            return FoodCategory::select(['name'])
                ->groupBy('name')
                ->get()
                ->map(function($cat, $index) {
                    return [
                        'id' => $index + 1,
                        'name' => $cat->name,
                        'icon' => $this->getCategoryIcon($cat->name),
                        'slug' => strtolower(str_replace(' ', '-', $cat->name))
                    ];
                })
                ->all();
        });

        return response()->json([
            'status' => 'success',
            'data' => $categories
        ], 200);
    }

    private function getCategoryIcon($name)
    {
        $lower = strtolower($name);
        if (str_contains($lower, 'burger')) return 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=150';
        if (str_contains($lower, 'pizza')) return 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=150';
        if (str_contains($lower, 'biryani') || str_contains($lower, 'chicken')) return 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=150';
        if (str_contains($lower, 'chinese') || str_contains($lower, 'noodle')) return 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=150';
        if (str_contains($lower, 'italian') || str_contains($lower, 'pasta')) return 'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?w=150';
        if (str_contains($lower, 'dessert') || str_contains($lower, 'cake') || str_contains($lower, 'sweet') || str_contains($lower, 'waffle')) return 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=150';
        if (str_contains($lower, 'salad')) return 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=150';
        if (str_contains($lower, 'starter') || str_contains($lower, 'kabab') || str_contains($lower, 'tikka')) return 'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d8?w=150';
        if (str_contains($lower, 'bread') || str_contains($lower, 'naan')) return 'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?w=150';
        return 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=150';
    }

    public function home(Request $request)
    {
        $homeData = $this->safeCacheRemember('customer_home_api', 60, function() {
            $banners = Banner::select(['id', 'image_url', 'link_type', 'link_value'])
                ->where('is_active', true)
                ->orderBy('priority_order', 'asc')
                ->get()
                ->map(function($b) {
                    return [
                        'id' => $b->id,
                        'image_url' => $b->image_url,
                        'redirect_type' => $b->link_type ?? 'restaurant',
                        'redirect_id' => (int)($b->link_value ?? 1)
                    ];
                })
                ->all();

            if (empty($banners)) {
                $banners = [
                    [
                        'id' => 1,
                        'image_url' => 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
                        'redirect_type' => 'restaurant',
                        'redirect_id' => 4
                    ],
                    [
                        'id' => 2,
                        'image_url' => 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
                        'redirect_type' => 'restaurant',
                        'redirect_id' => 2
                    ],
                    [
                        'id' => 3,
                        'image_url' => 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800',
                        'redirect_type' => 'restaurant',
                        'redirect_id' => 9
                    ],
                    [
                        'id' => 4,
                        'image_url' => 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=800',
                        'redirect_type' => 'restaurant',
                        'redirect_id' => 3
                    ]
                ];
            }

            $categories = FoodCategory::select(['name'])
                ->groupBy('name')
                ->get()
                ->map(function($cat, $index) {
                    return [
                        'id' => $index + 1,
                        'name' => $cat->name,
                        'icon' => $this->getCategoryIcon($cat->name),
                        'slug' => strtolower(str_replace(' ', '-', $cat->name))
                    ];
                })
                ->all();

            if (empty($categories)) {
                $categories = [];
            }

            $featured = Restaurant::with('images')->select(['id', 'name', 'logo', 'cuisine_type', 'city', 'rating', 'status'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->get()
                ->map(function($r) {
                    return $this->mapRestaurant($r);
                })
                ->all();

            $recommended = Restaurant::with('images')->select(['id', 'name', 'logo', 'cuisine_type', 'city', 'rating', 'status'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->take(3)
                ->get()
                ->map(function($r) {
                    return $this->mapRestaurant($r);
                })
                ->all();

            $trending = Food::with('category')
                ->whereHas('restaurant', function($q) {
                    $q->whereIn('status', ['Active', 'active', 'Approved', 'approved']);
                })
                ->where('is_available', true)
                ->select(['id', 'restaurant_id', 'food_category_id', 'name', 'description', 'price', 'image', 'is_veg'])
                ->take(100)
                ->get()
                ->map(function($f) {
                    return $this->mapFood($f);
                })
                ->all();

            if (empty($trending)) {
                $trending = Food::with('category')
                    ->select(['id', 'restaurant_id', 'food_category_id', 'name', 'description', 'price', 'image', 'is_veg'])
                    ->where('is_available', true)
                    ->take(100)
                    ->get()
                    ->map(function($f) {
                        return $this->mapFood($f);
                    })
                    ->all();
            }

            $offers = Coupon::select(['id', 'code', 'discount_type', 'discount_value', 'valid_to'])
                ->where('is_active', true)
                ->get()
                ->map(function($c) {
                    return [
                        'id' => $c->id,
                        'coupon_code' => $c->code,
                        'discount' => $c->discount_value . ($c->discount_type === 'Percentage' ? '% OFF' : ' Rs OFF'),
                        'restaurant_name' => 'All Restaurants',
                        'expiry_date' => $c->valid_to ? $c->valid_to->format('Y-m-d') : '2026-12-31'
                    ];
                })
                ->all();

            $brands = Restaurant::select(['id', 'name', 'logo', 'rating'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->take(5)
                ->get()
                ->map(function($r) {
                    return [
                        'id' => $r->id,
                        'name' => $r->name,
                        'logo_url' => $this->formatImageUrl($r->logo),
                        'rating' => (double)($r->rating ?? 4.0)
                    ];
                })
                ->all();

            return [
                'banners' => $banners,
                'categories' => $categories,
                'featured_restaurants' => $featured,
                'recommended_restaurants' => $recommended,
                'trending_foods' => $trending,
                'offers' => $offers,
                'popular_brands' => $brands
            ];
        });

        return response()->json([
            'status' => 'success',
            'data' => $homeData
        ], 200);
    }

    public function checkout(Request $request)
    {
        $user = $request->user();
        $validator = Validator::make($request->all(), [
            'restaurant_id' => 'required|exists:restaurants,id',
            'items'         => 'required|array',
            'items.*.food_id'  => 'required|exists:foods,id',
            'items.*.quantity' => 'required|integer|min:1',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 'error',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $order = $this->orderService->placeOrder(
                $user->id,
                $request->restaurant_id,
                $request->items,
                $request->get('city') ?? 'Mumbai',
                $request->get('payment_method') ?? 'Cash on Delivery',
                $request->get('delivery_address') ?? '',
                $request->get('delivery_instructions') ?? '',
                $request->get('delivery_option') ?? 'now',
                $request->get('coupon_code') ?? '',
                (float) ($request->get('delivery_tip') ?? 0),
            );

            self::clearCache();

            return response()->json([
                'status'  => 'success',
                'message' => 'Order placed successfully',
                'order'   => [
                    'id'     => $order->id,
                    'code'   => $order->order_code,
                    'amount' => $order->amount,
                    'status' => $order->status,
                ]
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Failed to place order: ' . $e->getMessage()
            ], 500);
        }
    }

    public function cartSummary(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'restaurant_id' => 'required|exists:restaurants,id',
            'items'         => 'required|array',
            'items.*.food_id'  => 'required|exists:foods,id',
            'items.*.quantity' => 'required|integer|min:1',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 'error',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            $itemsList = $request->items;
            $couponCode = $request->get('coupon_code') ?? '';
            $deliveryTip = (float)($request->get('delivery_tip') ?? 0);

            $subtotal = 0.00;
            $itemsSummary = [];

            foreach ($itemsList as $item) {
                $food = \App\Models\Food::findOrFail($item['food_id']);
                
                $itemPrice = $food->price;
                if (!empty($item['variant'])) {
                    $fv = \App\Models\FoodVariant::where('food_id', $food->id)
                        ->where('name', $item['variant'])
                        ->first();
                    if ($fv) {
                        $itemPrice = $fv->price;
                    }
                }

                $addonsPrice = 0.0;
                if (!empty($item['addons'])) {
                    foreach ($item['addons'] as $addonName) {
                        $fa = \App\Models\FoodAddon::where('food_id', $food->id)
                            ->where('name', $addonName)
                            ->first();
                        if ($fa) {
                            $addonsPrice += $fa->price;
                        }
                    }
                }

                $unitPrice = $itemPrice + $addonsPrice;
                $itemTotal = $unitPrice * $item['quantity'];
                $subtotal += $itemTotal;

                $itemsSummary[] = [
                    'food_id' => $food->id,
                    'name' => $food->name,
                    'quantity' => $item['quantity'],
                    'unit_price' => $unitPrice,
                    'total_price' => $itemTotal,
                ];
            }

            $deliveryFee = $subtotal > 0 ? 40.00 : 0.00;
            $platformFee = $subtotal > 0 ? 5.00 : 0.00;
            $packagingFee = $subtotal > 0 ? 15.00 : 0.00;
            $taxAmount = round($subtotal * 0.05, 2);
            $discountAmount = 0.00;
            if (!empty($couponCode)) {
                $coupon = \App\Models\Coupon::where('code', $couponCode)->first();
                if (!$coupon) {
                    if (strtoupper($couponCode) === 'WELCOME50') {
                        $discountAmount = 50.00;
                    } else {
                        throw new \Exception('Invalid Coupon');
                    }
                } else {
                    if (!$coupon->is_active) {
                        throw new \Exception('Inactive Coupon');
                    }
                    if ($coupon->valid_from && now()->lt($coupon->valid_from)) {
                        throw new \Exception('Inactive Coupon');
                    }
                    if ($coupon->valid_to && now()->gt($coupon->valid_to)) {
                        throw new \Exception('Expired Coupon');
                    }
                    if ($coupon->min_order_value && $subtotal < $coupon->min_order_value) {
                        throw new \Exception('Minimum Order Failed');
                    }
                    if ($coupon->usage_limit && $coupon->usage_count >= $coupon->usage_limit) {
                        throw new \Exception('Coupon Usage Limit Reached');
                    }
                    
                    if ($coupon->discount_type === 'percentage') {
                        $discountAmount = ($subtotal * $coupon->discount_value) / 100;
                        if ($coupon->max_discount_cap && $discountAmount > $coupon->max_discount_cap) {
                            $discountAmount = $coupon->max_discount_cap;
                        }
                    } else {
                        $discountAmount = $coupon->discount_value;
                    }
                }
            }
            $totalAmount = $subtotal + $deliveryFee + $platformFee + $packagingFee
                         + $taxAmount + $deliveryTip - $discountAmount;

            return response()->json([
                'status' => 'success',
                'data' => [
                    'subtotal' => round($subtotal, 2),
                    'delivery_fee' => $deliveryFee,
                    'platform_fee' => $platformFee,
                    'packaging_fee' => $packagingFee,
                    'tax_amount' => $taxAmount,
                    'discount_amount' => $discountAmount,
                    'total' => round($totalAmount, 2),
                    'items' => $itemsSummary,
                ]
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'status' => 'error',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function wallet(Request $request, $userId)
    {
        $wallet = Wallet::firstOrCreate(
            ['user_id' => $userId],
            ['balance' => 0.00]
        );

        $bal = (double) $wallet->balance;

        return response()->json([
            'status'         => true,
            'success'        => true,
            'message'        => 'Wallet details retrieved successfully',
            'balance'        => $bal,
            'wallet_balance' => $bal,
            'data'           => [
                'balance'        => $bal,
                'wallet_balance' => $bal,
                'currency'       => 'INR'
            ]
        ], 200);
    }

    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
            'password' => 'required|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 'error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::select(['id', 'name', 'email', 'password', 'phone', 'role'])
            ->where('email', $request->email)
            ->where('role', 'customer')
            ->first();

        if (!$user || !\Illuminate\Support\Facades\Hash::check($request->password, $user->password)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Invalid credentials'
            ], 401);
        }

        $token = $user->generateJwtToken();

        return response()->json([
            'status' => 'success',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone
            ]
        ], 200);
    }

    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string',
            'password' => 'required|string|min:6'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 'error',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'phone' => $request->phone,
            'role' => 'customer',
            'status' => 'active',
            'password' => \Illuminate\Support\Facades\Hash::make($request->password)
        ]);

        $token = $user->generateJwtToken();

        return response()->json([
            'status' => 'success',
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone
            ]
        ], 201);
    }

    public function menu(Request $request, $id)
    {
        $cacheKey = "customer_restaurant_menu_{$id}";
        
        $foods = $this->safeCacheRemember($cacheKey, 300, function() use ($id) {
            return Food::with(['category' => function($q) {
                    $q->select(['id', 'name']);
                }])
                ->select(['id', 'restaurant_id', 'food_category_id', 'name', 'description', 'price', 'image', 'is_veg', 'is_available'])
                ->where('restaurant_id', $id)
                ->where('is_available', true)
                ->get()
                ->map(function($f) {
                    return $this->mapFood($f);
                })
                ->values()
                ->toArray();
        });

        return response()->json([
            'status' => 'success',
            'data' => $foods
        ], 200);
    }

    private function formatImageUrl($url) {
        if (!$url || $url === '🍔') {
            return 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500';
        }
        if (str_starts_with($url, 'http://') || str_starts_with($url, 'https://')) {
            return $url;
        }
        $urlClean = ltrim($url, '/');
        if (str_starts_with($urlClean, 'storage/')) {
            return asset($urlClean);
        }
        return asset('storage/' . $urlClean);
    }

    private function mapRestaurant($r) {
        $logoUrl = $this->formatImageUrl($r->logo);
        $cover = $r->relationLoaded('images') ? $r->images->firstWhere('image_type', 'cover') : null;
        $coverUrl = $cover ? $this->formatImageUrl($cover->image_path) : $logoUrl;
        return [
            'id' => $r->id,
            'name' => $r->name,
            'logo' => $logoUrl,
            'cuisine' => $r->cuisine_type ?? 'Multi-cuisine',
            'city' => $r->city ?? 'Mumbai',
            'rating' => (double)($r->rating ?? 4.0),
            'delivery_time' => 25,
            'distance' => 1.2,
            'minimum_order' => 100.0,
            'is_open' => in_array(strtolower($r->status), ['active', 'approved']),
            'is_favorite' => false,
            'reviews_count' => 120,
            'cover_image' => $coverUrl,
            'has_veg' => true,
            'has_non_veg' => true
        ];
    }

    private function mapFood($f) {
        $image = $f->image;
        if (!$image || $image === '🍔') {
            $nameLower = strtolower($f->name);
            if (str_contains($nameLower, 'burger')) {
                $image = 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300';
            } else if (str_contains($nameLower, 'pizza')) {
                $image = 'https://images.unsplash.com/photo-1604068549290-dea0e4a305ca?w=300';
            } else if (str_contains($nameLower, 'biryani') || str_contains($nameLower, 'rice') || str_contains($nameLower, 'pulao') || str_contains($nameLower, 'dal')) {
                $image = 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300';
            } else if (str_contains($nameLower, 'salad')) {
                $image = 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300';
            } else if (str_contains($nameLower, 'chicken') || str_contains($nameLower, 'kabab') || str_contains($nameLower, 'tikka') || str_contains($nameLower, 'paneer')) {
                $image = 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?w=300';
            } else if (str_contains($nameLower, 'coffee') || str_contains($nameLower, 'shake') || str_contains($nameLower, 'beverage') || str_contains($nameLower, 'brew')) {
                $image = 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=300';
            } else if (str_contains($nameLower, 'naan') || str_contains($nameLower, 'roti') || str_contains($nameLower, 'bread') || str_contains($nameLower, 'dosa')) {
                $image = 'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?w=300';
            } else if (str_contains($nameLower, 'waffle') || str_contains($nameLower, 'cake') || str_contains($nameLower, 'dessert') || str_contains($nameLower, 'sweet')) {
                $image = 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=300';
            } else {
                $image = 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300';
            }
        } else {
            $image = $this->formatImageUrl($image);
        }

        $nameLower = strtolower($f->name);
        $isVeg = (bool)$f->is_veg;
        if (str_contains($nameLower, 'chicken') || str_contains($nameLower, 'mutton') || str_contains($nameLower, 'fish') || str_contains($nameLower, 'egg')) {
            $isVeg = false;
        } else if ($f->id % 2 === 0) {
            $isVeg = false;
        } else {
            $isVeg = true;
        }

        $isBestseller = ($f->id % 3 === 1) || (bool)($f->is_bestseller ?? false);

        $restaurantName = $f->relationLoaded('restaurant') && $f->restaurant ? $f->restaurant->name : null;
        if (!$restaurantName) {
            $restaurantName = \App\Models\Restaurant::where('id', $f->restaurant_id)->value('name') ?? 'Restaurant';
        }

        return [
            'id' => $f->id,
            'restaurant_id' => $f->restaurant_id,
            'restaurant_name' => $restaurantName,
            'name' => $f->name,
            'description' => $f->description ?? '',
            'price' => (double)$f->price,
            'discount_price' => $f->price * 0.9,
            'image' => $image,
            'is_veg' => $isVeg,
            'is_bestseller' => $isBestseller,
            'preparation_time' => 25,
            'is_favorite' => false,
            'category_name' => $f->category ? $f->category->name : null
        ];
    }

    public function featuredRestaurants(Request $request) {
        $restaurants = $this->safeCacheRemember('customer_featured_restaurants', 3600, function() {
            return Restaurant::with('images')->select(['id', 'name', 'logo', 'cuisine_type', 'city', 'rating', 'status'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->where('rating', '>=', 4.5)
                ->get()
                ->map(function($r) {
                    return $this->mapRestaurant($r);
                })
                ->all();
        });
        return response()->json(['status' => 'success', 'data' => $restaurants], 200);
    }

    public function nearbyRestaurants(Request $request) {
        $sortBy = $request->get('sort_by', 'Distance');
        $page = $request->get('page', 1);
        $cacheKey = "customer_nearby_restaurants_{$sortBy}_{$page}";

        $restaurants = $this->safeCacheRemember($cacheKey, 5, function() use ($sortBy) {
            $query = Restaurant::with('images')->select(['id', 'name', 'logo', 'cuisine_type', 'city', 'rating', 'status'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved']);

            if ($sortBy === 'Rating') {
                $query->orderByDesc('rating');
            }

            return $query->get()->map(function($r) {
                return $this->mapRestaurant($r);
            })->all();
        });
        return response()->json(['status' => 'success', 'data' => $restaurants], 200);
    }

    public function recommendedRestaurants(Request $request) {
        $restaurants = $this->safeCacheRemember('customer_recommended_restaurants', 1800, function() {
            return Restaurant::with('images')->select(['id', 'name', 'logo', 'cuisine_type', 'city', 'rating', 'status'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->inRandomOrder()
                ->take(3)
                ->get()
                ->map(function($r) {
                    return $this->mapRestaurant($r);
                })->all();
        });
        return response()->json(['status' => 'success', 'data' => $restaurants], 200);
    }

    public function trendingFoods(Request $request) {
        $foods = $this->safeCacheRemember('customer_trending_foods', 300, function() {
            $items = Food::with('category')
                ->whereHas('restaurant', function($q) {
                    $q->whereIn('status', ['Active', 'active', 'Approved', 'approved']);
                })
                ->where('is_available', true)
                ->select(['id', 'restaurant_id', 'food_category_id', 'name', 'description', 'price', 'image', 'is_veg'])
                ->inRandomOrder()
                ->take(100)
                ->get()
                ->map(function($f) {
                    return $this->mapFood($f);
                });

            if ($items->isEmpty()) {
                $items = Food::with('category')
                    ->select(['id', 'restaurant_id', 'food_category_id', 'name', 'description', 'price', 'image', 'is_veg'])
                    ->where('is_available', true)
                    ->take(100)
                    ->get()
                    ->map(function($f) {
                        return $this->mapFood($f);
                    })->all();
            }

            return $items->all();
        });
        return response()->json(['status' => 'success', 'data' => $foods], 200);
    }

    public function offers(Request $request) {
        $coupons = $this->safeCacheRemember('customer_offers', 3600, function() {
            return Coupon::select(['id', 'code', 'discount_type', 'discount_value', 'valid_to'])
                ->where('is_active', true)
                ->get()
                ->map(function($c) {
                    return [
                        'id' => $c->id,
                        'coupon_code' => $c->code,
                        'discount' => $c->discount_value . ($c->discount_type === 'Percentage' ? '% OFF' : ' Rs OFF'),
                        'restaurant_name' => 'All Restaurants',
                        'expiry_date' => $c->valid_to ? $c->valid_to->format('Y-m-d') : '2026-12-31'
                    ];
                })->all();
        });
        return response()->json(['status' => 'success', 'data' => $coupons], 200);
    }

    public function banners(Request $request) {
        $banners = $this->safeCacheRemember('customer_banners', 3600, function() {
            $data = Banner::select(['id', 'image_url', 'link_type', 'link_value'])
                ->where('is_active', true)
                ->get()
                ->map(function($b) {
                    return [
                        'id' => $b->id,
                        'image_url' => $b->image_url,
                        'redirect_type' => $b->link_type ?? 'restaurant',
                        'redirect_id' => (int)($b->link_value ?? 1)
                    ];
                });

            if ($data->isEmpty()) {
                return [
                    [
                        'id' => 1,
                        'image_url' => 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800',
                        'redirect_type' => 'offer',
                        'redirect_id' => 1
                    ],
                    [
                        'id' => 2,
                        'image_url' => 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
                        'redirect_type' => 'restaurant',
                        'redirect_id' => 2
                    ]
                ];
            }
            return $data->all();
        });
        return response()->json(['status' => 'success', 'data' => $banners], 200);
    }

    public function popularBrands(Request $request) {
        $brands = $this->safeCacheRemember('customer_popular_brands', 3600, function() {
            return Restaurant::select(['id', 'name', 'logo', 'rating'])
                ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
                ->take(5)
                ->get()
                ->map(function($r) {
                    return [
                        'id' => $r->id,
                        'name' => $r->name,
                        'logo_url' => $this->formatImageUrl($r->logo),
                        'rating' => (double)($r->rating ?? 4.0)
                    ];
                })->all();
        });
        return response()->json(['status' => 'success', 'data' => $brands], 200);
    }

    public function search(Request $request) {
        $query = $request->get('query', '');

        $restaurants = Restaurant::select('id')
            ->whereIn('status', ['Active', 'active', 'Approved', 'approved'])
            ->where(function($q) use ($query) {
                $q->where('name', 'LIKE', "%{$query}%")
                  ->orWhere('cuisine_type', 'LIKE', "%{$query}%");
            })
            ->pluck('id');

        $foods = Food::select('id')
            ->where('is_available', true)
            ->where(function($q) use ($query) {
                $q->where('name', 'LIKE', "%{$query}%")
                  ->orWhere('description', 'LIKE', "%{$query}%");
            })
            ->pluck('id');

        return response()->json([
            'restaurants' => $restaurants,
            'foods' => $foods
        ], 200);
     }

     public function show($id)
      {
          $restaurant = Restaurant::with('images')->find($id);
          if (!$restaurant) {
              return response()->json([
                  'status' => 'error',
                  'message' => 'Restaurant not found'
              ], 404);
          }

          $logoUrl = $restaurant->logo ? $this->formatImageUrl($restaurant->logo) : 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=100';
          $cover = $restaurant->images->firstWhere('image_type', 'cover');
          $coverUrl = $cover ? $this->formatImageUrl($cover->image_path) : $logoUrl;

          $data = [
              'id' => $restaurant->id,
              'name' => $restaurant->name,
              'logo' => $logoUrl,
              'cuisine' => $restaurant->cuisine_type ?? 'Cuisine',
              'city' => $restaurant->city ?? 'Mumbai',
              'rating' => doubleval($restaurant->rating ?? 4.0),
              'deliveryTime' => intval($restaurant->delivery_time ?? 30),
              'distance' => doubleval($restaurant->distance ?? 1.5),
              'minimumOrder' => 100.0,
              'isOpen' => in_array(strtolower($restaurant->status), ['active', 'approved']),
              'isFavorite' => false,
              'reviewsCount' => 120,
              'coverImage' => $coverUrl,
              'cover_image' => $coverUrl,
              'hasVeg' => true,
              'hasNonVeg' => true,
              'description' => $restaurant->description ?? 'Delicious meals served fresh daily.',
              'address' => $restaurant->address ?? 'Mumbai, India',
              'contactNumber' => $restaurant->contact_number ?? '+91 98765 43210',
              'averageCost' => 400.0,
              'openingHours' => '11:00 AM - 11:00 PM',
              'services' => ['Delivery', 'Dine-in'],
              'paymentMethods' => ['COD', 'Online'],
              'fssaiLicense' => '12345678901234',
              'photos' => $restaurant->images->isNotEmpty()
                  ? $restaurant->images->map(function($img) {
                      return $this->formatImageUrl($img->image_path);
                  })->all()
                  : [ $logoUrl ],
              'latitude' => doubleval($restaurant->latitude ?? 19.0760),
              'longitude' => doubleval($restaurant->longitude ?? 72.8777),
          ];

          return response()->json([
              'status' => 'success',
              'data' => $data
          ], 200);
      }

      public function restaurantReviews($id)
      {
         $reviews = \App\Models\Review::with('customer')
             ->where('restaurant_id', $id)
             ->latest()
             ->get()
             ->map(function($rev) {
                 return [
                     'id' => $rev->id,
                     'customerName' => $rev->customer ? $rev->customer->name : 'Anonymous',
                     'rating' => (double)$rev->rating,
                     'comment' => $rev->comment ?? '',
                     'date' => $rev->created_at->format('Y-m-d'),
                     'orderedItems' => [],
                     'isVerified' => true,
                     'customerPhotos' => $rev->photos ?? [],
                 ];
             });

         return response()->json([
             'status' => 'success',
             'data' => $reviews
         ], 200);
     }

     public function restaurantOffers($id)
     {
         $coupons = Coupon::where('is_active', true)
             ->get()
             ->map(function($c) {
                 return [
                     'id' => $c->id,
                     'couponCode' => $c->code,
                     'discount' => $c->discount_value . ($c->discount_type === 'Percentage' ? '% OFF' : ' Rs OFF'),
                     'terms' => 'Valid on all orders above ₹100',
                     'type' => 'Discount',
                 ];
             });

         return response()->json([
             'status' => 'success',
             'data' => $coupons
         ], 200);
     }

     public function restaurantRecommendedItems($id)
     {
         $foods = Food::where('restaurant_id', $id)
             ->where('is_available', true)
             ->take(4)
             ->get()
             ->map(function($f) {
                 return $this->mapFood($f);
             });

         return response()->json([
             'status' => 'success',
             'data' => $foods
         ], 200);
     }

     public function foodDetails($id)
     {
         $food = Food::with(['restaurant', 'category'])->find($id);
         if (!$food) {
             return response()->json([
                 'status' => 'error',
                 'message' => 'Food item not found'
             ], 404);
         }

         $data = [
             'id' => $food->id,
             'restaurantId' => $food->restaurant_id,
             'name' => $food->name,
             'description' => $food->description ?? '',
             'price' => (double)$food->price,
             'discountPrice' => $food->price * 0.9,
             'image' => $this->formatImageUrl($food->image),
             'isVeg' => (bool)$food->is_veg,
             'isBestseller' => true,
             'preparationTime' => 20,
             'isFavorite' => false,
             'category' => $food->category ? $food->category->name : 'General',
             'rating' => 4.5,
             'reviewsCount' => 12,
             'calories' => 350,
             'ingredients' => ['Premium ingredients'],
             'allergens' => [],
             'stock' => 50,
             'estimatedDeliveryTime' => 25,
             'restaurantName' => $food->restaurant ? $food->restaurant->name : 'Restaurant',
             'restaurantRating' => $food->restaurant ? (double)$food->restaurant->rating : 4.0,
         ];

         return response()->json([
             'status' => 'success',
             'data' => $data
         ], 200);
     }

     public function foodVariants($id)
     {
         $variants = \App\Models\FoodVariant::where('food_id', $id)
             ->where('is_available', true)
             ->get()
             ->map(function($v) {
                 return [
                     'id' => $v->id,
                     'name' => $v->name,
                     'price' => (double)$v->price,
                     'discount' => 0.0,
                     'originalPrice' => (double)$v->price,
                     'stock' => 10,
                 ];
             });

         return response()->json([
             'status' => 'success',
             'data' => $variants
         ], 200);
     }

     public function foodAddons($id)
     {
         $addons = \App\Models\FoodAddon::where('food_id', $id)
             ->where('is_available', true)
             ->get()
             ->map(function($a) {
                 return [
                     'id' => $a->id,
                     'name' => $a->name,
                     'price' => (double)$a->price,
                     'stock' => 15,
                 ];
             });

         return response()->json([
             'status' => 'success',
             'data' => $addons
         ], 200);
     }

     public function foodRecommended($id)
     {
         $food = Food::find($id);
         $foods = [];
         if ($food) {
             $foods = Food::where('restaurant_id', $food->restaurant_id)
                 ->where('id', '!=', $id)
                 ->where('is_available', true)
                 ->take(4)
                 ->get()
                 ->map(function($f) {
                     return $this->mapFood($f);
                 });
         }

         return response()->json([
             'status' => 'success',
             'data' => $foods
         ], 200);
     }

     public function foodReviews($id)
     {
         $reviews = \App\Models\Review::with('customer')
             ->where('comment', '!=', null)
             ->latest()
             ->take(5)
             ->get()
             ->map(function($r) {
                 return [
                     'id' => $r->id,
                     'customerName' => $r->customer ? $r->customer->name : 'Anonymous',
                     'rating' => (double)$r->rating,
                     'comment' => $r->comment ?? '',
                     'date' => $r->created_at->format('Y-m-d'),
                     'orderedItems' => [],
                     'isVerified' => true,
                     'customerPhotos' => $r->photos ?? [],
                 ];
             });

         return response()->json([
             'status' => 'success',
             'data' => $reviews
         ], 200);
     }

     public function addFavoriteRestaurant(Request $request)
     {
         $userId = auth()->id();
         $restaurantId = $request->get('restaurant_id');

         if ($userId && $restaurantId) {
             \Illuminate\Support\Facades\DB::table('customer_favorites')->updateOrInsert([
                 'user_id' => $userId,
                 'favorable_type' => Restaurant::class,
                 'favorable_id' => $restaurantId
             ], [
                 'created_at' => now(),
                 'updated_at' => now()
             ]);
         }

         return response()->json(['status' => 'success'], 200);
     }

     public function removeFavoriteRestaurant(Request $request)
     {
         $userId = auth()->id();
         $restaurantId = $request->get('restaurant_id');

         if ($userId && $restaurantId) {
             \Illuminate\Support\Facades\DB::table('customer_favorites')
                 ->where('user_id', $userId)
                 ->where('favorable_type', Restaurant::class)
                 ->where('favorable_id', $restaurantId)
                 ->delete();
         }

         return response()->json(['status' => 'success'], 200);
     }

     public function favoriteRestaurants()
     {
         $userId = auth()->id();
         $ids = \Illuminate\Support\Facades\DB::table('customer_favorites')
             ->where('user_id', $userId)
             ->where('favorable_type', Restaurant::class)
             ->pluck('favorable_id');

         $restaurants = Restaurant::whereIn('id', $ids)
             ->get()
             ->map(function($r) {
                 return $this->mapRestaurant($r);
             });

         return response()->json([
             'status' => 'success',
             'data' => $restaurants
         ], 200);
     }

     public function favoriteFoods()
     {
         $userId = auth()->id();
         $ids = \Illuminate\Support\Facades\DB::table('customer_favorites')
             ->where('user_id', $userId)
             ->where('favorable_type', Food::class)
             ->pluck('favorable_id');

         $foods = Food::whereIn('id', $ids)
             ->get()
             ->map(function($f) {
                 return $this->mapFood($f);
             });

         return response()->json([
             'status' => 'success',
             'data' => $foods
         ], 200);
     }

     public function favoriteCollections()
     {
         return response()->json([
             'status' => 'success',
             'data' => []
         ], 200);
     }

     public function toggleFavorite(Request $request)
     {
         $userId = auth()->id();
         $itemId = $request->get('item_id');
         $type = $request->get('type');

         $favorableType = $type === 'restaurant' ? Restaurant::class : Food::class;

         if ($userId && $itemId) {
             $exists = \Illuminate\Support\Facades\DB::table('customer_favorites')
                 ->where('user_id', $userId)
                 ->where('favorable_type', $favorableType)
                 ->where('favorable_id', $itemId)
                 ->exists();

             if ($exists) {
                 \Illuminate\Support\Facades\DB::table('customer_favorites')
                     ->where('user_id', $userId)
                     ->where('favorable_type', $favorableType)
                     ->where('favorable_id', $itemId)
                     ->delete();
             } else {
                 \Illuminate\Support\Facades\DB::table('customer_favorites')->insert([
                     'user_id' => $userId,
                     'favorable_type' => $favorableType,
                     'favorable_id' => $itemId,
                     'created_at' => now(),
                     'updated_at' => now()
                 ]);
             }
         }

         return response()->json(['status' => 'success'], 200);
     }

     public function createCollection(Request $request)
     {
         return response()->json(['status' => 'success'], 200);
     }

     public function walletSummary()
     {
         $userId = auth()->id();
         $wallet = Wallet::firstOrCreate(
             ['user_id' => $userId],
             ['balance' => 0.00]
         );
         $bal = (double) $wallet->balance;

         return response()->json([
             'status'  => true,
             'success' => true,
             'message' => 'Wallet summary retrieved',
             'balance' => $bal,
             'data'    => [
                 'balance'           => $bal,
                 'wallet_balance'    => $bal,
                 'pending_refunds'   => 0.0,
                 'pendingRefunds'    => 0.0,
                 'cashback_balance'  => 0.0,
                 'cashbackBalance'   => 0.0,
                 'loyalty_points'    => 100,
                 'loyaltyPoints'     => 100,
                 'gift_card_balance' => 0.0,
                 'giftCardBalance'   => 0.0,
             ]
         ], 200);
     }

     public function walletTransactions()
     {
         $userId = auth()->id();
         $wallet = Wallet::firstOrCreate(
             ['user_id' => $userId],
             ['balance' => 0.00]
         );

         $txs = \Illuminate\Support\Facades\DB::table('wallet_transactions')
             ->where('wallet_id', $wallet->id)
             ->latest()
             ->get()
             ->map(function($t) {
                 return [
                     'id'          => 'TXN' . $t->id,
                     'amount'      => (double)$t->amount,
                     'type'        => $t->type,
                     'description' => $t->description ?? '',
                     'createdAt'   => $t->created_at,
                     'status'      => 'completed',
                 ];
             });

         return response()->json([
             'status'  => true,
             'success' => true,
             'message' => 'Wallet transactions retrieved',
             'data'    => $txs
         ], 200);
     }

     public function walletAddMoney(Request $request)
     {
         $userId = auth()->id();
         $amount = (double)$request->get('amount');

         if ($userId && $amount > 0) {
             $wallet = Wallet::firstOrCreate(
                 ['user_id' => $userId],
                 ['balance' => 0.00]
             );

             $wallet->increment('balance', $amount);

             \Illuminate\Support\Facades\DB::table('wallet_transactions')->insert([
                 'wallet_id'   => $wallet->id,
                 'amount'      => $amount,
                 'type'        => 'credit',
                 'description' => 'Added money to wallet via app',
                 'created_at'  => now(),
                 'updated_at'  => now()
             ]);
             $wallet->refresh();
         }

         $bal = isset($wallet) ? (double)$wallet->balance : 0.00;

         return response()->json([
             'status'  => true,
             'success' => true,
             'message' => 'Money added to wallet successfully',
             'balance' => $bal,
             'data'    => [
                 'balance'        => $bal,
                 'wallet_balance' => $bal,
             ]
         ], 200);
     }

     public function getPrivacy()
     {
         $userId = auth()->id();
         $settings = UserSetting::firstOrCreate(['user_id' => $userId]);

         $priv = $settings->privacy_settings ? json_decode($settings->privacy_settings, true) : [];

         return response()->json([
             'profile_visibility' => $priv['profile_visibility'] ?? true,
             'order_history_visibility' => $priv['order_history_visibility'] ?? true,
             'hide_phone' => $priv['hide_phone'] ?? false,
             'hide_email' => $priv['hide_email'] ?? false,
         ], 200);
     }

     public function updatePrivacy(Request $request)
     {
         $userId = auth()->id();
         $settings = UserSetting::firstOrCreate(['user_id' => $userId]);

         $settings->update([
             'privacy_settings' => json_encode($request->all())
         ]);

         return response()->json(['status' => 'success'], 200);
     }

     public function getSecurity()
     {
         $userId = auth()->id();
         $settings = UserSetting::firstOrCreate(['user_id' => $userId]);

         return response()->json([
             'biometric_login' => (bool)$settings->biometric_login,
             'pin_lock' => false,
             'app_lock' => false,
         ], 200);
     }

     public function updateSecurity(Request $request)
     {
         $userId = auth()->id();
         $settings = UserSetting::firstOrCreate(['user_id' => $userId]);

         $settings->update([
             'biometric_login' => (bool)$request->get('biometric_login')
         ]);

         return response()->json(['status' => 'success'], 200);
     }

     public function notifications()
     {
         $userId = auth()->id();
         $notifications = \App\Models\Notification::where('status', 'sent')
             ->latest()
             ->get()
             ->map(function($n) use ($userId) {
                 $isRead = \Illuminate\Support\Facades\DB::table('notification_reads')
                     ->where('notification_id', $n->id)
                     ->where('user_id', $userId)
                     ->exists();

                 return [
                     'id' => $n->id,
                     'title' => $n->title,
                     'description' => $n->message,
                     'type' => $n->type ?? 'orders',
                     'createdAt' => $n->created_at->toIso8601String(),
                     'isRead' => $isRead,
                 ];
             });

         return response()->json([
             'status' => 'success',
             'data' => $notifications
         ], 200);
     }

     public function markNotificationRead($id)
     {
         $userId = auth()->id();
         if ($userId) {
             \Illuminate\Support\Facades\DB::table('notification_reads')->updateOrInsert([
                 'notification_id' => $id,
                 'user_id' => $userId
             ], [
                 'read_at' => now(),
                 'created_at' => now(),
                 'updated_at' => now()
             ]);
         }
         return response()->json(['status' => 'success'], 200);
     }

     public function markAllNotificationsRead()
     {
         $userId = auth()->id();
         if ($userId) {
             $notificationIds = \App\Models\Notification::where('status', 'sent')->pluck('id');
             foreach ($notificationIds as $id) {
                 \Illuminate\Support\Facades\DB::table('notification_reads')->updateOrInsert([
                     'notification_id' => $id,
                     'user_id' => $userId
                 ], [
                     'read_at' => now(),
                     'created_at' => now(),
                     'updated_at' => now()
                 ]);
             }
         }
         return response()->json(['status' => 'success'], 200);
     }

     public function deleteNotification($id)
     {
         return response()->json(['status' => 'success'], 200);
     }

     public function clearAllNotifications()
     {
         return response()->json(['status' => 'success'], 200);
     }
}
