<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

class CacheService
{
    /**
     * Invalidate restaurant cache.
     */
    public static function invalidateRestaurantCache(?int $restaurantId = null): void
    {
        try {
            Cache::forget('customer_restaurants');
            Cache::forget('customer_featured_restaurants');
            Cache::forget('customer_recommended_restaurants');
            Cache::forget('customer_home_api');
            if ($restaurantId) {
                Cache::forget("customer_restaurant_detail_{$restaurantId}");
                Cache::forget("customer_restaurant_menu_{$restaurantId}");
            }
        } catch (\Throwable $e) {
            Log::warning("Cache invalidation failed: " . $e->getMessage());
        }
    }

    /**
     * Invalidate food / menu cache.
     */
    public static function invalidateMenuCache(?int $restaurantId = null): void
    {
        try {
            Cache::forget('customer_trending_foods');
            Cache::forget('customer_categories_all');
            Cache::forget('customer_home_api');
            if ($restaurantId) {
                Cache::forget("customer_restaurant_menu_{$restaurantId}");
            }
        } catch (\Throwable $e) {
            Log::warning("Cache invalidation failed: " . $e->getMessage());
        }
    }

    /**
     * Invalidate order cache.
     */
    public static function invalidateOrderCache(?int $userId = null, ?int $orderId = null): void
    {
        try {
            Cache::forget('dashboard_kpi_stats');
            Cache::forget('dashboard_order_status_stats');
            Cache::forget('dashboard_recent_orders_10');
            if ($userId) {
                Cache::forget("customer_orders_{$userId}");
            }
            if ($orderId) {
                Cache::forget("order_detail_{$orderId}");
            }
        } catch (\Throwable $e) {
            Log::warning("Cache invalidation failed: " . $e->getMessage());
        }
    }

    /**
     * Invalidate banners & offers cache.
     */
    public static function invalidateBannerCache(): void
    {
        try {
            Cache::forget('customer_banners');
            Cache::forget('customer_offers');
            Cache::forget('customer_popular_brands');
            Cache::forget('customer_home_api');
        } catch (\Throwable $e) {
            Log::warning("Cache invalidation failed: " . $e->getMessage());
        }
    }
}
