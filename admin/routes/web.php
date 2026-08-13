<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminAuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\RestaurantApprovalController;
use App\Http\Controllers\DeliveryPartnerController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\FinanceController;
use App\Http\Controllers\PromotionController;
use App\Http\Controllers\AnalyticsController;
use App\Http\Controllers\HomeController;
use App\Http\Controllers\CmsController;
use App\Http\Controllers\AdminProfileController;
use App\Http\Controllers\AppReleaseController;

// ─────────────────────────────────────────────────────────────────────────────
// Public Landing Page
// ─────────────────────────────────────────────────────────────────────────────
Route::get('/', [HomeController::class, 'index'])->name('home');

// Public App Downloads
Route::get('/downloads/customer.apk', [AppReleaseController::class, 'downloadCustomerApk'])->name('downloads.customer');
Route::get('/downloads/vender.apk', [AppReleaseController::class, 'downloadVenderApk'])->name('downloads.vender');
Route::get('/downloads/delivery.apk', [AppReleaseController::class, 'downloadDeliveryApk'])->name('downloads.delivery');

// ─────────────────────────────────────────────────────────────────────────────
// Admin Auth — Guest only (redirect to dashboard if already logged in)
// ─────────────────────────────────────────────────────────────────────────────
Route::middleware('admin.guest')->group(function () {
    Route::get('/admin/login',  [AdminAuthController::class, 'showLogin'])->name('admin.login');
    Route::post('/admin/login', [AdminAuthController::class, 'login'])->name('admin.login.submit');
});

// ─────────────────────────────────────────────────────────────────────────────
// Admin Auth — Logout (authenticated required)
// ─────────────────────────────────────────────────────────────────────────────
Route::post('/admin/logout', [AdminAuthController::class, 'logout'])
    ->middleware('admin.auth')
    ->name('admin.logout');

// ─────────────────────────────────────────────────────────────────────────────
// Protected Admin Routes
// ─────────────────────────────────────────────────────────────────────────────
Route::middleware('admin.auth')->group(function () {

    // Dashboard
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('admin.dashboard');
    Route::get('/profile',   [DashboardController::class, 'profile'])->name('admin.profile');

    // Centralized Document Verification
    Route::get('/verification', [\App\Http\Controllers\DocumentVerificationController::class, 'index'])->name('admin.verification');

    // Admin Profile REST APIs
    Route::prefix('api/admin')->group(function() {
        Route::get('/profile', [AdminProfileController::class, 'getProfile']);
        Route::put('/profile', [AdminProfileController::class, 'updateProfile']);
        Route::post('/profile/photo', [AdminProfileController::class, 'uploadPhoto']);
        Route::post('/change-password', [AdminProfileController::class, 'changePassword']);
        Route::post('/two-factor', [AdminProfileController::class, 'toggleTwoFactor']);
        Route::get('/login-history', [AdminProfileController::class, 'getLoginHistory']);
        Route::get('/active-sessions', [AdminProfileController::class, 'getActiveSessions']);
        Route::post('/active-sessions/logout', [AdminProfileController::class, 'logoutSession']);
        Route::delete('/account', [AdminProfileController::class, 'deleteAccount']);
    });

    // Users
    Route::prefix('users')->name('admin.users.')->group(function () {
        Route::get('/customers',        [UserController::class, 'customers'])->name('customers');
        Route::get('/restaurants',      [UserController::class, 'restaurants'])->name('restaurants');
        Route::get('/delivery-partners',[UserController::class, 'deliveryPartners'])->name('delivery-partners');
        Route::get('/roles',            [UserController::class, 'roles'])->name('roles');
    });

    // Restaurant Approvals
    Route::prefix('approval')->name('admin.approval.')->group(function () {
        Route::get('/queue',        [RestaurantApprovalController::class, 'queue'])->name('queue');
        Route::get('/kyc/{id}',     [RestaurantApprovalController::class, 'kyc'])->name('kyc');
        Route::get('/status/{id}',  [RestaurantApprovalController::class, 'status'])->name('status');
    });

    // Delivery Partners
    Route::prefix('delivery')->name('admin.delivery.')->group(function () {
        Route::get('/queue',    [DeliveryPartnerController::class, 'queue'])->name('queue');
        Route::get('/kyc/{id}',[DeliveryPartnerController::class, 'kyc'])->name('kyc');
        Route::get('/vehicles', [DeliveryPartnerController::class, 'vehicles'])->name('vehicles');
        Route::get('/earnings', [DeliveryPartnerController::class, 'earnings'])->name('earnings');
    });

    // Orders
    Route::prefix('orders')->name('admin.orders.')->group(function () {
        Route::get('/overall',       [OrderController::class, 'overall'])->name('overall');
        Route::get('/tracking',      [OrderController::class, 'tracking'])->name('tracking');
        Route::get('/refunds',       [OrderController::class, 'refunds'])->name('refunds');
        Route::get('/cancellations', [OrderController::class, 'cancellations'])->name('cancellations');
        Route::get('/complaints',    [OrderController::class, 'complaints'])->name('complaints');
    });

    // Finance
    Route::prefix('finance')->name('admin.finance.')->group(function () {
        Route::get('/commissions',                        [FinanceController::class, 'commissions'])->name('commissions');
        Route::get('/payouts',                            [FinanceController::class, 'payouts'])->name('payouts');
        Route::get('/payouts/download/{type}/{name}',     [FinanceController::class, 'downloadInvoice'])->name('payouts.download');
        Route::get('/taxes',                              [FinanceController::class, 'taxes'])->name('taxes');
        Route::get('/taxes/report',                       [FinanceController::class, 'generateTaxReport'])->name('taxes.report');
        Route::get('/reports',                            [FinanceController::class, 'reports'])->name('reports');
        Route::get('/reports/download/{type}',            [FinanceController::class, 'generateFinanceReport'])->name('reports.download');
    });

    // Promotions
    Route::prefix('promotions')->name('admin.promotions.')->group(function () {
        Route::get('/coupons',  [PromotionController::class, 'coupons'])->name('coupons');
        Route::get('/referrals',[PromotionController::class, 'referrals'])->name('referrals');
        Route::get('/featured', [PromotionController::class, 'featured'])->name('featured');
    });

    // Analytics
    Route::prefix('analytics')->name('admin.analytics.')->group(function () {
        Route::get('/revenue',     [AnalyticsController::class, 'revenue'])->name('revenue');
        Route::get('/user-growth', [AnalyticsController::class, 'userGrowth'])->name('user-growth');
        Route::get('/restaurants', [AnalyticsController::class, 'restaurants'])->name('restaurants');
        Route::get('/delivery',    [AnalyticsController::class, 'delivery'])->name('delivery');
    });

    // CMS
    Route::prefix('cms')->name('admin.cms.')->group(function () {
        Route::get('/landing',       [CmsController::class, 'landing'])->name('landing');
        Route::get('/banners',       [CmsController::class, 'banners'])->name('banners');
        Route::get('/notifications', [CmsController::class, 'notifications'])->name('notifications');
    });

    // APK Management
    Route::get('/apk-management', [AppReleaseController::class, 'index'])->name('admin.apk-management');
    Route::post('/apk-management/store', [AppReleaseController::class, 'store'])->name('admin.apk-management.store');
    Route::post('/apk-management/toggle-live/{id}', [AppReleaseController::class, 'toggleLive'])->name('admin.apk-management.toggle-live');
    Route::post('/apk-management/toggle-download/{id}', [AppReleaseController::class, 'toggleDownloadStatus'])->name('admin.apk-management.toggle-download');
    Route::delete('/apk-management/{id}', [AppReleaseController::class, 'destroy'])->name('admin.apk-management.delete');
});
