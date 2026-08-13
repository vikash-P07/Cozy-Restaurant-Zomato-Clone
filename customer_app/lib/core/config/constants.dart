class AppConstants {
  static const String appName = 'COZY CUSTOMER';
  
  // Connect to Localhost from Physical Device: 10.222.29.194:8000 (both on same WiFi)
  // Connect to Localhost from Android Emulator: 10.0.2.2:8000
  static const String apiBaseUrl = 'https://client1.mackystech.in/api/v1';

  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String googleLoginEndpoint = '/auth/google-login';
  static const String appleLoginEndpoint = '/auth/apple-login';
  static const String sendOtpEndpoint = '/auth/send-otp';
  static const String verifyOtpEndpoint = '/auth/verify-otp';
  static const String resendOtpEndpoint = '/auth/resend-otp';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
  static const String refreshTokenEndpoint = '/auth/refresh-token';
  static const String logoutEndpoint = '/auth/logout';
  static const String logoutAllEndpoint = '/auth/logout-all';
  static const String profileEndpoint = '/auth/profile';
  static const String deleteAccountEndpoint = '/auth/delete-account';
  static const String restaurantsEndpoint = '/customer/restaurants';
  static const String checkoutEndpoint = '/customer/checkout';
  static const String walletEndpoint = '/customer/wallet'; // /customer/wallet/{userId}
  
  static const String homeEndpoint = '/customer/home';
  static const String categoriesEndpoint = '/customer/categories';
  static const String bannersEndpoint = '/customer/banners';
  static const String featuredRestaurantsEndpoint = '/customer/restaurants/featured';
  static const String nearbyRestaurantsEndpoint = '/customer/restaurants/nearby';
  static const String recommendedRestaurantsEndpoint = '/customer/restaurants/recommended';
  static const String trendingFoodsEndpoint = '/customer/trending-foods';
  static const String offersEndpoint = '/customer/offers';
  static const String popularBrandsEndpoint = '/customer/popular-brands';
  static const String searchEndpoint = '/customer/search';

  // Order Endpoints
  static const String ordersEndpoint          = '/customer/orders';
  static const String activeOrdersEndpoint    = '/customer/orders/active';
  static const String completedOrdersEndpoint = '/customer/orders/completed';
  static const String cancelledOrdersEndpoint = '/customer/orders/cancelled';

  // Local Storage Keys
  static const String tokenKey = 'jwt_auth_token';
  static const String userIdKey = 'user_id_key';
  static const String userEmailKey = 'user_email_key';
  static const String userPhoneKey = 'user_phone_key';
  static const String userNameKey = 'user_name_key';
  static const String themeKey = 'theme_preference_key';

  static String sanitizeUrl(String? url, {String? fallback}) {
    final defaultFallback = fallback ?? 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300';
    if (url == null || url.trim().isEmpty || url == '🍔') {
      return defaultFallback;
    }
    
    final uri = Uri.parse(apiBaseUrl);
    final base = '${uri.scheme}://${uri.host}:${uri.port}';

    if (url.startsWith('http://') || url.startsWith('https://')) {
      if (url.contains('localhost') || url.contains('127.0.0.1')) {
        final incomingUri = Uri.parse(url);
        final hostPort = incomingUri.hasPort ? '${incomingUri.host}:${incomingUri.port}' : incomingUri.host;
        return url.replaceFirst('${incomingUri.scheme}://$hostPort', base);
      }
      return url;
    }
    
    final cleanPath = url.startsWith('/') ? url : '/$url';
    if (cleanPath.startsWith('/storage/')) {
      return '$base$cleanPath';
    }
    if (cleanPath.startsWith('/uploads/menu/') || cleanPath.startsWith('/uploads/profile/') || cleanPath.startsWith('/uploads/documents/')) {
      return '$base/storage$cleanPath';
    }
    if (cleanPath.startsWith('/uploads/')) {
      return '$base$cleanPath';
    }
    return '$base/storage$cleanPath';
  }
}
