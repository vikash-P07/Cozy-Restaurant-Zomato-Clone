<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\V1\CustomerApiController;
use App\Http\Controllers\Api\V1\OrderController;
use App\Http\Controllers\AdminAuthController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\RestaurantDashboardApiController;
use App\Http\Controllers\Api\V1\RestaurantOrdersApiController;
use App\Http\Controllers\Api\V1\RestaurantAuthController;
use App\Http\Controllers\Api\V1\RestaurantMenuApiController;
use App\Http\Controllers\Api\V1\RestaurantEarningsApiController;
use App\Http\Controllers\Api\V1\RestaurantReviewsApiController;
use App\Http\Controllers\Api\V1\RestaurantNotificationApiController;
use App\Http\Controllers\Api\V1\RiderAuthController;
use App\Http\Controllers\Api\V1\RiderEarningsApiController;
use App\Http\Controllers\Api\V1\RiderProfileApiController;
use App\Http\Controllers\Api\V1\RiderHistoryApiController;
use App\Http\Controllers\Api\V1\RiderNotificationApiController;
use App\Http\Controllers\Api\V1\RiderPerformanceApiController;
use App\Http\Controllers\Api\V1\RiderRewardsApiController;
use App\Http\Controllers\Api\V1\SystemApiController;
use App\Http\Controllers\Api\V1\SettingsApiController;
use App\Http\Controllers\Api\V1\LocationApiController;
use App\Http\Controllers\Api\V1\AuthApiController;
use App\Http\Controllers\Api\V1\ProfileApiController;
use App\Http\Controllers\Api\V1\AppReleaseApiController;

$registerRiderRoutes = function() {
    Route::post('/login/mobile', [RiderAuthController::class, 'loginMobile']);
    Route::post('/login/email', [RiderAuthController::class, 'loginEmail']);
    Route::post('/send-otp', [RiderAuthController::class, 'sendOtp']);
    Route::post('/verify-otp', [RiderAuthController::class, 'verifyOtp']);
    Route::post('/forgot-password', [RiderAuthController::class, 'forgotPassword']);
    Route::post('/reset-password', [RiderAuthController::class, 'resetPassword']);

    Route::post('/register', [RiderAuthController::class, 'register']);

    Route::middleware('jwt.auth')->group(function() {
        Route::get('/profile', [RiderAuthController::class, 'profile']);
        Route::post('/logout', [RiderAuthController::class, 'logout']);
        Route::post('/logout-all', [RiderAuthController::class, 'logoutAll']);
        Route::post('/upload-profile', [RiderAuthController::class, 'uploadProfile']);
        Route::post('/upload-document', [RiderAuthController::class, 'uploadDocument']);
        Route::post('/upload-selfie', [RiderAuthController::class, 'uploadSelfie']);
        Route::get('/application-status', [RiderAuthController::class, 'applicationStatus']);
        Route::put('/update-application', [RiderAuthController::class, 'updateApplication']);
        Route::post('/resubmit', [RiderAuthController::class, 'resubmit']);

        // Dashboard & Status Routes
        Route::get('/dashboard', [RiderAuthController::class, 'dashboard']);
        Route::post('/status', [RiderAuthController::class, 'updateStatus']);
        Route::get('/available-orders', [RiderAuthController::class, 'availableOrders']);
        Route::get('/current-delivery', [RiderAuthController::class, 'currentDelivery']);
        Route::get('/performance', [RiderAuthController::class, 'performance']);

        // Order Actions
        Route::post('/orders/{id}/accept', [RiderAuthController::class, 'acceptOrder']);
        Route::post('/orders/{id}/pickup', [RiderAuthController::class, 'pickupOrder']);
        Route::post('/orders/{id}/deliver', [RiderAuthController::class, 'deliverOrder']);
        Route::post('/orders/{id}/reject', [RiderAuthController::class, 'rejectOrder']);
        Route::get('/orders', [RiderAuthController::class, 'orderHistory']);
        Route::get('/orders/{id}', [RiderAuthController::class, 'orderDetail']);

        // Flutter-compatible Delivery Request Routes
        Route::get('/delivery-requests', [RiderAuthController::class, 'deliveryRequests']);
        Route::get('/delivery-request/{id}', [RiderAuthController::class, 'deliveryRequestDetail']);
        Route::post('/delivery-request/{id}/accept', [RiderAuthController::class, 'acceptDeliveryRequest']);
        Route::post('/delivery-request/{id}/reject', [RiderAuthController::class, 'rejectDeliveryRequest']);
        Route::get('/nearby-orders', [RiderAuthController::class, 'nearbyOrders']);

        // Active Delivery Routes
        Route::get('/active-delivery', [RiderAuthController::class, 'activeDelivery']);
        Route::post('/start-navigation', [RiderAuthController::class, 'startNavigation']);
        Route::post('/update-location', [RiderAuthController::class, 'updateLocation']);
        Route::post('/arrived-restaurant', [RiderAuthController::class, 'arrivedRestaurant']);
        Route::post('/verify-pickup-otp', [RiderAuthController::class, 'verifyPickupOtp']);
        Route::post('/start-delivery', [RiderAuthController::class, 'startDelivery']);
        Route::post('/arrived-customer', [RiderAuthController::class, 'arrivedCustomer']);
        Route::post('/verify-delivery-otp', [RiderAuthController::class, 'verifyDeliveryOtp']);
        Route::post('/complete-delivery', [RiderAuthController::class, 'completeDelivery']);
        Route::post('/failed-delivery', [RiderAuthController::class, 'failedDelivery']);

        // Earnings & Wallet Routes
        Route::get('/earnings/dashboard', [RiderEarningsApiController::class, 'earningsDashboard']);
        Route::get('/earnings/history', [RiderEarningsApiController::class, 'earningsHistory']);
        Route::get('/wallet', [RiderEarningsApiController::class, 'wallet']);
        Route::get('/wallet/transactions', [RiderEarningsApiController::class, 'walletTransactions']);
        Route::get('/settlements', [RiderEarningsApiController::class, 'settlements']);
        Route::get('/incentives', [RiderEarningsApiController::class, 'incentives']);
        Route::post('/wallet/withdraw', [RiderEarningsApiController::class, 'withdraw']);
        Route::get('/withdrawal-history', [RiderEarningsApiController::class, 'withdrawalHistory']);

        // Profile & Settings Routes
        Route::get('/profile', [RiderProfileApiController::class, 'getProfile']);
        Route::put('/profile', [RiderProfileApiController::class, 'updateProfile']);
        Route::post('/profile/photo', [RiderProfileApiController::class, 'uploadPhoto']);
        Route::get('/documents', [RiderProfileApiController::class, 'getDocuments']);
        Route::post('/documents/upload', [RiderProfileApiController::class, 'uploadDocument']);
        Route::put('/bank-details', [RiderProfileApiController::class, 'updateBankDetails']);
        Route::put('/settings', [RiderProfileApiController::class, 'updateSettings']);
        Route::post('/change-password', [RiderProfileApiController::class, 'changePassword']);
        Route::post('/logout', [RiderProfileApiController::class, 'logout']);
        Route::post('/logout-all', [RiderProfileApiController::class, 'logoutAll']);
        Route::post('/delete-account', [RiderProfileApiController::class, 'deleteAccount']);
        Route::get('/support/faqs', [RiderProfileApiController::class, 'getFaqs']);
        Route::post('/support/ticket', [RiderProfileApiController::class, 'createTicket']);

        // Delivery History Routes
        Route::get('/delivery-history', [RiderHistoryApiController::class, 'index']);
        Route::get('/delivery-history/{id}', [RiderHistoryApiController::class, 'show']);

        // Notification Routes
        Route::get('/notifications', [RiderNotificationApiController::class, 'index']);
        Route::get('/notifications/{id}', [RiderNotificationApiController::class, 'show']);
        Route::post('/notifications/read', [RiderNotificationApiController::class, 'read']);
        Route::post('/notifications/read-all', [RiderNotificationApiController::class, 'readAll']);
        Route::delete('/notifications/{id}', [RiderNotificationApiController::class, 'destroy']);

        // Performance & Ratings Routes
        Route::get('/performance', [RiderPerformanceApiController::class, 'getPerformance']);
        Route::get('/ratings', [RiderPerformanceApiController::class, 'getRatings']);
        Route::get('/reviews', [RiderPerformanceApiController::class, 'getReviews']);
        Route::get('/statistics', [RiderPerformanceApiController::class, 'getStatistics']);
        Route::post('/report-review', [RiderPerformanceApiController::class, 'reportReview']);

        // Achievements & Rewards Routes
        Route::get('/achievements', [RiderRewardsApiController::class, 'getAchievements']);
        Route::get('/rewards', [RiderRewardsApiController::class, 'getRewards']);
    });
};

Route::prefix('rider')->group($registerRiderRoutes);
Route::prefix('v1/delivery')->group($registerRiderRoutes);

Route::prefix('auth')->group(function() {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/google-login', [AuthController::class, 'googleLogin']);
    Route::post('/apple-login', [AuthController::class, 'appleLogin']);
    Route::post('/send-otp', [AuthController::class, 'sendOtp']);
    Route::post('/verify-otp', [AuthController::class, 'verifyOtp']);
    Route::post('/resend-otp', [AuthController::class, 'resendOtp']);
    Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
    Route::post('/reset-password', [AuthController::class, 'resetPassword']);
    Route::post('/refresh-token', [AuthController::class, 'refreshToken']);

    Route::middleware('jwt.auth')->group(function() {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::post('/logout-all', [AuthController::class, 'logoutAll']);
        Route::get('/profile', [AuthController::class, 'profile']);
        Route::put('/profile', [AuthController::class, 'updateProfile']);
        Route::delete('/delete-account', [AuthController::class, 'deleteAccount']);
    });
});

Route::prefix('v1')->group(function() {
    // Legacy mapping or direct endpoints
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/register', [AuthController::class, 'register']);

    Route::prefix('auth')->group(function() {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
        Route::post('/google-login', [AuthController::class, 'googleLogin']);
        Route::post('/apple-login', [AuthController::class, 'appleLogin']);
        Route::post('/send-otp', [AuthController::class, 'sendOtp']);
        Route::post('/verify-otp', [AuthController::class, 'verifyOtp']);
        Route::post('/resend-otp', [AuthController::class, 'resendOtp']);
        Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
        Route::post('/reset-password', [AuthController::class, 'resetPassword']);
        Route::post('/refresh-token', [AuthController::class, 'refreshToken']);

        Route::middleware('jwt.auth')->group(function() {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::post('/logout-all', [AuthController::class, 'logoutAll']);
            Route::get('/profile', [AuthController::class, 'profile']);
            Route::put('/profile', [AuthController::class, 'updateProfile']);
            Route::delete('/delete-account', [AuthController::class, 'deleteAccount']);
        });
    });

    // Customer APIs
    Route::post('/customer/login', [CustomerApiController::class, 'login']);
    Route::post('/customer/register', [CustomerApiController::class, 'register']);
    Route::get('/customer/home', [CustomerApiController::class, 'home']);
    Route::get('/customer/categories', [CustomerApiController::class, 'categories']);
    Route::get('/customer/restaurants/featured', [CustomerApiController::class, 'featuredRestaurants']);
    Route::get('/customer/restaurants/nearby', [CustomerApiController::class, 'nearbyRestaurants']);
    Route::get('/customer/restaurants/recommended', [CustomerApiController::class, 'recommendedRestaurants']);
    Route::get('/customer/restaurants', [CustomerApiController::class, 'restaurants']);
    Route::get('/customer/restaurants/{id}', [CustomerApiController::class, 'show']);
    Route::get('/customer/restaurants/{id}/menu', [CustomerApiController::class, 'menu']);
    Route::get('/customer/trending-foods', [CustomerApiController::class, 'trendingFoods']);
    Route::get('/customer/offers', [CustomerApiController::class, 'offers']);
    Route::get('/customer/banners', [CustomerApiController::class, 'banners']);
    Route::get('/customer/popular-brands', [CustomerApiController::class, 'popularBrands']);
    Route::get('/customer/search', [CustomerApiController::class, 'search']);
    Route::get('/customer/wallet/{userId}', [CustomerApiController::class, 'wallet']);

    // Customer Order APIs
    Route::get('/customer/orders', [OrderController::class, 'myOrders']);
    Route::get('/customer/orders/active', [OrderController::class, 'activeOrders']);
    Route::get('/customer/orders/completed', [OrderController::class, 'completedOrders']);
    Route::get('/customer/orders/cancelled', [OrderController::class, 'cancelledOrders']);
    Route::get('/customer/orders/{id}', [OrderController::class, 'orderDetail']);
    Route::post('/customer/orders/{id}/cancel', [OrderController::class, 'cancelOrder']);

    // Dashboard APIs
    Route::get('/dashboard/stats', [App\Http\Controllers\Api\V1\DashboardApiController::class, 'stats']);
});

// Admin Auth Routes
Route::post('/admin/auth/login', [AdminAuthController::class, 'login']);
Route::post('/v1/admin/auth/login', [AdminAuthController::class, 'login']);

$registerAdminRoutes = function() {
    Route::get('/auth/me', [AdminAuthController::class, 'me']);
    Route::post('/auth/logout', [AdminAuthController::class, 'logout']);

    Route::prefix('dashboard')->group(function() {
        Route::get('/', [App\Http\Controllers\Api\DashboardApiController::class, 'index']);
        Route::get('/revenue-chart', [App\Http\Controllers\Api\DashboardApiController::class, 'revenueChart']);
        Route::get('/order-status', [App\Http\Controllers\Api\DashboardApiController::class, 'orderStatus']);
        Route::get('/recent-orders', [App\Http\Controllers\Api\DashboardApiController::class, 'recentOrders']);
    });

    Route::prefix('orders')->group(function() {
        Route::get('/overall', [App\Http\Controllers\Api\DashboardApiController::class, 'overallOrders']);
    });

    Route::prefix('cms')->group(function() {
        Route::get('/landing', [App\Http\Controllers\Api\CmsApiController::class, 'getLanding']);
        Route::put('/landing/{section}', [App\Http\Controllers\Api\CmsApiController::class, 'updateLanding']);
        Route::post('/landing/hero-image', [App\Http\Controllers\Api\CmsApiController::class, 'uploadHeroImage']);

        Route::get('/banners', [App\Http\Controllers\Api\CmsApiController::class, 'getBanners']);
        Route::post('/banners', [App\Http\Controllers\Api\CmsApiController::class, 'createBanner']);
        Route::post('/banners/{id}', [App\Http\Controllers\Api\CmsApiController::class, 'updateBanner']);
        Route::delete('/banners/{id}', [App\Http\Controllers\Api\CmsApiController::class, 'deleteBanner']);
        Route::patch('/banners/{id}/toggle', [App\Http\Controllers\Api\CmsApiController::class, 'toggleBanner']);
        Route::post('/banners/reorder', [App\Http\Controllers\Api\CmsApiController::class, 'reorderBanners']);

        Route::get('/lookup/restaurants', [App\Http\Controllers\Api\CmsApiController::class, 'getRestaurants']);
        Route::get('/lookup/coupons', [App\Http\Controllers\Api\CmsApiController::class, 'getCoupons']);
        Route::get('/lookup/users', [App\Http\Controllers\Api\CmsApiController::class, 'getUsers']);
    });

    Route::prefix('notifications')->group(function() {
        Route::post('/send', [App\Http\Controllers\Api\CmsApiController::class, 'sendNotification']);
        Route::post('/schedule', [App\Http\Controllers\Api\CmsApiController::class, 'scheduleNotification']);
        Route::get('/history', [App\Http\Controllers\Api\CmsApiController::class, 'getNotificationsHistory']);
        Route::delete('/{id}', [App\Http\Controllers\Api\CmsApiController::class, 'cancelNotification']);
    });

    Route::prefix('users')->group(function() {
        // Customers
        Route::patch('/customers/{id}/toggle', [App\Http\Controllers\Api\UserApiController::class, 'toggleCustomerStatus']);
        Route::get('/customers/{id}/profile', [App\Http\Controllers\Api\UserApiController::class, 'getCustomerProfile']);

        // Restaurants
        Route::post('/restaurants', [App\Http\Controllers\Api\UserApiController::class, 'createRestaurant']);
        Route::put('/restaurants/{id}', [App\Http\Controllers\Api\UserApiController::class, 'updateRestaurant']);
        Route::patch('/restaurants/{id}/status', [App\Http\Controllers\Api\UserApiController::class, 'toggleRestaurantStatus']);

        // Delivery Partners
        Route::get('/delivery-partners/{id}/profile', [App\Http\Controllers\Api\UserApiController::class, 'getDeliveryPartnerProfile']);

        // Roles
        Route::get('/roles/{id}', [App\Http\Controllers\Api\UserApiController::class, 'getRolePermissions']);
        Route::post('/roles', [App\Http\Controllers\Api\UserApiController::class, 'saveRole']);
        Route::put('/roles/{id}', [App\Http\Controllers\Api\UserApiController::class, 'updateRole']);
    });

    Route::prefix('documents')->group(function() {
        Route::get('/stats', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'stats']);
        Route::get('/', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'index']);
        Route::get('/pending', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'pending']);
        Route::get('/{id}', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'show']);
        Route::post('/upload', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'upload']);
        Route::post('/{id}/approve', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'approve']);
        Route::post('/{id}/reject', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'reject']);
        Route::post('/{id}/request-reupload', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'requestReupload']);
        Route::get('/{id}/history', [App\Http\Controllers\Api\DocumentVerificationApiController::class, 'history']);
    });

    Route::prefix('approval')->group(function() {
        Route::post('/{id}/document-status', [App\Http\Controllers\Api\RestaurantApprovalApiController::class, 'updateDocumentStatus']);
        Route::post('/{id}/decide', [App\Http\Controllers\Api\RestaurantApprovalApiController::class, 'decide']);
        Route::post('/{id}/toggle-status', [App\Http\Controllers\Api\RestaurantApprovalApiController::class, 'toggleStatus']);
    });

    Route::prefix('delivery')->group(function() {
        Route::post('/{id}/kyc-status', [App\Http\Controllers\Api\DeliveryPartnerApiController::class, 'updateKycDocStatus']);
        Route::post('/{id}/kyc-decide', [App\Http\Controllers\Api\DeliveryPartnerApiController::class, 'kycDecide']);
        Route::post('/{id}/verify-vehicle', [App\Http\Controllers\Api\DeliveryPartnerApiController::class, 'verifyVehicle']);
        Route::post('/{id}/payout', [App\Http\Controllers\Api\DeliveryPartnerApiController::class, 'processPayout']);
        Route::post('/payout-bulk', [App\Http\Controllers\Api\DeliveryPartnerApiController::class, 'processPayoutBulk']);
    });

    Route::prefix('orders')->group(function() {
        Route::get('/tracking-active', [App\Http\Controllers\Api\OrderApiController::class, 'getActiveTracking']);
        Route::post('/{id}/refund', [App\Http\Controllers\Api\OrderApiController::class, 'decideRefund']);
        
        // Complaints
        Route::get('/complaints/{id}', [App\Http\Controllers\Api\OrderApiController::class, 'getComplaintDetails']);
        Route::post('/complaints/{id}/reply', [App\Http\Controllers\Api\OrderApiController::class, 'postComplaintReply']);
        Route::post('/complaints/{id}/resolve', [App\Http\Controllers\Api\OrderApiController::class, 'resolveComplaint']);
    });

    Route::prefix('finance')->group(function() {
        Route::put('/commission-settings', [App\Http\Controllers\Api\FinanceApiController::class, 'updateSettings']);
        Route::post('/restaurants/{id}/commission-override', [App\Http\Controllers\Api\FinanceApiController::class, 'overrideCommission']);
    });

    Route::prefix('promotions')->group(function() {
        Route::post('/coupons', [App\Http\Controllers\Api\PromotionApiController::class, 'storeCoupon']);
        Route::patch('/coupons/{id}/toggle', [App\Http\Controllers\Api\PromotionApiController::class, 'toggleCoupon']);
        Route::post('/campaigns', [App\Http\Controllers\Api\PromotionApiController::class, 'storeCampaign']);
        Route::patch('/campaigns/{id}/toggle', [App\Http\Controllers\Api\PromotionApiController::class, 'toggleCampaign']);
        Route::post('/featured', [App\Http\Controllers\Api\PromotionApiController::class, 'addFeatured']);
        Route::patch('/featured/reorder', [App\Http\Controllers\Api\PromotionApiController::class, 'reorderFeatured']);
        Route::delete('/featured/{id}', [App\Http\Controllers\Api\PromotionApiController::class, 'removeFeatured']);
    });
};

Route::middleware(['web', 'admin.auth'])->prefix('admin')->group($registerAdminRoutes);
Route::middleware(['web', 'admin.auth'])->prefix('v1/admin')->group($registerAdminRoutes);
Route::middleware(['web', 'admin.auth'])->group($registerAdminRoutes);

$registerRestaurantRoutes = function() {
    Route::post('/send-otp', [RestaurantAuthController::class, 'sendOtp']);
    Route::post('/verify-otp', [RestaurantAuthController::class, 'verifyOtp']);
    Route::post('/login', [RestaurantAuthController::class, 'login']);
    Route::post('/refresh-token', [RestaurantAuthController::class, 'refreshToken']);

    Route::middleware('restaurant.jwt')->group(function() {
        Route::post('/logout', [RestaurantAuthController::class, 'logout']);
        Route::post('/logout-all', [RestaurantAuthController::class, 'logoutAll']);
        Route::get('/profile', [RestaurantAuthController::class, 'profile']);
        Route::get('/status', [RestaurantAuthController::class, 'status']);
        Route::post('/register', [RestaurantAuthController::class, 'register']);
        Route::post('/upload-logo', [RestaurantAuthController::class, 'uploadLogo']);
        Route::post('/upload-cover', [RestaurantAuthController::class, 'uploadCover']);
        Route::post('/upload-gallery', [RestaurantAuthController::class, 'uploadGallery']);
        Route::post('/upload-documents', [RestaurantAuthController::class, 'uploadDocuments']);
        Route::put('/update-registration', [RestaurantAuthController::class, 'updateRegistration']);

        // Profile, Settings, Location & Password Management routes
        Route::put('/profile', [RestaurantAuthController::class, 'updateProfile']);
        Route::put('/location', [RestaurantAuthController::class, 'updateLocation']);
        Route::put('/settings', [RestaurantAuthController::class, 'updateSettings']);
        Route::put('/change-password', [RestaurantAuthController::class, 'changePassword']);

        // Dashboard & Status API Integration
        Route::get('/dashboard', [RestaurantDashboardApiController::class, 'dashboard']);
        Route::get('/orders/recent', [RestaurantDashboardApiController::class, 'recentOrders']);
        Route::get('/notifications', [RestaurantDashboardApiController::class, 'notifications']);
        Route::post('/notifications/read', [RestaurantDashboardApiController::class, 'markNotificationRead']);
        Route::post('/status/update', [RestaurantDashboardApiController::class, 'updateStatus']);
        Route::get('/statistics', [RestaurantDashboardApiController::class, 'statistics']);

        // Orders API Integration
        Route::get('/orders', [RestaurantOrdersApiController::class, 'index']);
        Route::get('/orders/counts', [RestaurantOrdersApiController::class, 'counts']);
        Route::get('/orders/stream', [RestaurantOrdersApiController::class, 'stream']);
        Route::get('/orders/{id}', [RestaurantOrdersApiController::class, 'show']);
        Route::post('/orders/{id}/accept', [RestaurantOrdersApiController::class, 'accept']);
        Route::post('/orders/{id}/reject', [RestaurantOrdersApiController::class, 'reject']);
        Route::post('/orders/{id}/preparing', [RestaurantOrdersApiController::class, 'preparing']);
        Route::post('/orders/{id}/ready', [RestaurantOrdersApiController::class, 'ready']);

        // Menu & Category Management APIs
        Route::get('/menu', [RestaurantMenuApiController::class, 'indexMenu']);
        Route::post('/menu', [RestaurantMenuApiController::class, 'storeMenu']);
        Route::put('/menu/{id}', [RestaurantMenuApiController::class, 'updateMenu']);
        Route::delete('/menu/{id}', [RestaurantMenuApiController::class, 'destroyMenu']);

        Route::get('/categories', [RestaurantMenuApiController::class, 'indexCategories']);
        Route::post('/categories', [RestaurantMenuApiController::class, 'storeCategory']);
        Route::put('/categories/{id}', [RestaurantMenuApiController::class, 'updateCategory']);
        Route::delete('/categories/{id}', [RestaurantMenuApiController::class, 'destroyCategory']);

        Route::post('/menu/upload-image', [RestaurantMenuApiController::class, 'uploadImage']);
        Route::post('/menu/upload-gallery', [RestaurantMenuApiController::class, 'uploadGallery']);
        Route::post('/menu/update-stock', [RestaurantMenuApiController::class, 'updateStock']);

        // Earnings & Payout APIs
        Route::get('/earnings/dashboard', [RestaurantEarningsApiController::class, 'dashboard']);
        Route::get('/earnings/history', [RestaurantEarningsApiController::class, 'history']);
        Route::get('/settlements', [RestaurantEarningsApiController::class, 'settlements']);
        Route::get('/transactions', [RestaurantEarningsApiController::class, 'transactions']);
        Route::get('/commission', [RestaurantEarningsApiController::class, 'commission']);
        Route::get('/invoice/{id}', [RestaurantEarningsApiController::class, 'invoice']);

        // Reviews & Ratings APIs
        Route::get('/reviews', [RestaurantReviewsApiController::class, 'index']);
        Route::get('/reviews/analytics', [RestaurantReviewsApiController::class, 'analytics']);
        Route::get('/reviews/{id}', [RestaurantReviewsApiController::class, 'show']);
        Route::post('/reviews/{id}/reply', [RestaurantReviewsApiController::class, 'reply']);
        Route::post('/reviews/{id}/report', [RestaurantReviewsApiController::class, 'report']);

        // Bank Transfer API
        Route::post('/earnings/transfer', [RestaurantEarningsApiController::class, 'transferToBank']);

        // Notifications APIs
        Route::get('/notifications', [RestaurantNotificationApiController::class, 'index']);
        Route::get('/notifications/unread-count', [RestaurantNotificationApiController::class, 'unreadCount']);
        Route::get('/notifications/{id}', [RestaurantNotificationApiController::class, 'show']);
        Route::put('/notifications/{id}/read', [RestaurantNotificationApiController::class, 'markAsRead']);
        Route::put('/notifications/read-all', [RestaurantNotificationApiController::class, 'markAllAsRead']);
        Route::delete('/notifications/{id}', [RestaurantNotificationApiController::class, 'destroy']);
    });
};

Route::prefix('restaurant')->group($registerRestaurantRoutes);
Route::prefix('v1/restaurant')->group($registerRestaurantRoutes);

// =====================================================
// V1 — Public Routes (No Auth Required)
// =====================================================
Route::prefix('v1')->group(function () {

    // --- System Health ---
    Route::get('/system/health', [SystemApiController::class, 'health']);

    // --- App Settings & Version ---
    Route::get('/settings', [SettingsApiController::class, 'index']);
    Route::get('/settings/{key}', [SettingsApiController::class, 'show']);
    Route::get('/app-releases/check', [AppReleaseApiController::class, 'checkVersion']);

    // --- Location: Countries / States / Cities ---
    Route::get('/countries', [LocationApiController::class, 'countries']);
    Route::get('/countries/{id}/states', [LocationApiController::class, 'states']);
    Route::get('/states/{id}/cities', [LocationApiController::class, 'cities']);

    // --- Public Authentication ---
    Route::post('/auth/login', [AuthApiController::class, 'login']);
    Route::post('/auth/register', [AuthApiController::class, 'register']);
    Route::post('/auth/google-login', [AuthApiController::class, 'google']);
    Route::post('/auth/apple-login', [AuthApiController::class, 'apple']);
    Route::post('/auth/send-otp', [AuthApiController::class, 'sendOtp']);
    Route::post('/auth/verify-otp', [AuthApiController::class, 'verifyOtp']);
    Route::post('/auth/resend-otp', [AuthApiController::class, 'sendOtp']);
    Route::post('/auth/forgot-password', [AuthApiController::class, 'forgotPassword']);
    Route::post('/auth/reset-password', [AuthApiController::class, 'resetPassword']);
    Route::post('/auth/refresh-token', [AuthApiController::class, 'refreshToken']);

    // --- Public Customer Dashboard, Restaurants, Foods, etc. ---
    Route::get('/customer/home', [CustomerApiController::class, 'home']);
    Route::get('/customer/categories', [CustomerApiController::class, 'categories']);
    Route::get('/customer/restaurants', [CustomerApiController::class, 'restaurants']);
    Route::get('/customer/restaurants/featured', [CustomerApiController::class, 'featuredRestaurants']);
    Route::get('/customer/restaurants/nearby', [CustomerApiController::class, 'nearbyRestaurants']);
    Route::get('/customer/restaurants/recommended', [CustomerApiController::class, 'recommendedRestaurants']);
    Route::get('/customer/trending-foods', [CustomerApiController::class, 'trendingFoods']);
    Route::get('/customer/offers', [CustomerApiController::class, 'offers']);
    Route::get('/customer/banners', [CustomerApiController::class, 'banners']);
    Route::get('/customer/popular-brands', [CustomerApiController::class, 'popularBrands']);
    Route::get('/customer/search', [CustomerApiController::class, 'search']);
    Route::get('/customer/restaurants/{id}', [CustomerApiController::class, 'show']);
    Route::get('/customer/restaurants/{id}/menu', [CustomerApiController::class, 'menu']);
    Route::get('/customer/restaurants/{id}/reviews', [CustomerApiController::class, 'restaurantReviews']);
    Route::get('/customer/restaurants/{id}/offers', [CustomerApiController::class, 'restaurantOffers']);
    Route::get('/customer/restaurants/{id}/recommended-items', [CustomerApiController::class, 'restaurantRecommendedItems']);

    Route::get('/customer/foods/{id}', [CustomerApiController::class, 'foodDetails']);
    Route::get('/customer/foods/{id}/variants', [CustomerApiController::class, 'foodVariants']);
    Route::get('/customer/foods/{id}/addons', [CustomerApiController::class, 'foodAddons']);
    Route::get('/customer/foods/{id}/recommended', [CustomerApiController::class, 'foodRecommended']);
    Route::get('/customer/foods/{id}/reviews', [CustomerApiController::class, 'foodReviews']);

    // --- Authenticated routes ---
    Route::middleware('jwt.auth')->group(function () {
        Route::post('/auth/logout', [AuthApiController::class, 'logout']);
        Route::post('/auth/logout-all', [AuthApiController::class, 'logoutAll']);
        Route::delete('/auth/delete-account', [AuthApiController::class, 'deleteAccount']);
        Route::get('/auth/profile', [ProfileApiController::class, 'show']);
        Route::put('/auth/profile', [ProfileApiController::class, 'update']);
        Route::post('/auth/profile/photo', [ProfileApiController::class, 'uploadPhoto']);
        Route::delete('/auth/profile/photo', [ProfileApiController::class, 'removePhoto']);

        // Favorites
        Route::post('/customer/restaurants/favorite', [CustomerApiController::class, 'addFavoriteRestaurant']);
        Route::post('/customer/restaurants/favorite/delete', [CustomerApiController::class, 'removeFavoriteRestaurant']);
        Route::get('/customer/favorites/restaurants', [CustomerApiController::class, 'favoriteRestaurants']);
        Route::get('/customer/favorites/foods', [CustomerApiController::class, 'favoriteFoods']);
        Route::get('/customer/favorites/collections', [CustomerApiController::class, 'favoriteCollections']);
        Route::post('/customer/favorites', [CustomerApiController::class, 'toggleFavorite']);
        Route::post('/customer/favorites/collection', [CustomerApiController::class, 'createCollection']);

        // Cart & Checkout
        Route::post('/customer/checkout', [CustomerApiController::class, 'checkout']);
        Route::post('/customer/cart/summary', [CustomerApiController::class, 'cartSummary']);
        
        // Orders
        Route::get('/customer/orders', [OrderController::class, 'myOrders']);
        Route::get('/customer/orders/active', [OrderController::class, 'activeOrders']);
        Route::get('/customer/orders/completed', [OrderController::class, 'completedOrders']);
        Route::get('/customer/orders/cancelled', [OrderController::class, 'cancelledOrders']);
        Route::get('/customer/orders/{id}', [OrderController::class, 'orderDetail']);
        Route::post('/customer/orders/{id}/cancel', [OrderController::class, 'cancelOrder']);

        // Wallet
        Route::get('/customer/wallet/summary', [CustomerApiController::class, 'walletSummary']);
        Route::get('/customer/wallet/transactions', [CustomerApiController::class, 'walletTransactions']);
        Route::post('/customer/wallet/add-money', [CustomerApiController::class, 'walletAddMoney']);
        Route::get('/customer/wallet/{userId}', [CustomerApiController::class, 'wallet']);

        // Settings
        Route::get('/customer/privacy', [CustomerApiController::class, 'getPrivacy']);
        Route::put('/customer/privacy', [CustomerApiController::class, 'updatePrivacy']);
        Route::get('/customer/security', [CustomerApiController::class, 'getSecurity']);
        Route::put('/customer/security', [CustomerApiController::class, 'updateSecurity']);
        Route::delete('/customer/account', [AuthApiController::class, 'deleteAccount']);

        // Notifications
        Route::get('/customer/notifications', [CustomerApiController::class, 'notifications']);
        Route::put('/customer/notifications/{id}/read', [CustomerApiController::class, 'markNotificationRead']);
        Route::put('/customer/notifications/read-all', [CustomerApiController::class, 'markAllNotificationsRead']);
        Route::delete('/customer/notifications/{id}', [CustomerApiController::class, 'deleteNotification']);
        Route::delete('/customer/notifications', [CustomerApiController::class, 'clearAllNotifications']);
    });
});
