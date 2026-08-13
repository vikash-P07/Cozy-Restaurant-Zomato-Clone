class AppConstants {
  static const String appName = 'COZY Restaurant Partner';
  
  static String _environment = 'local';
  static String _serverBaseUrl = 'https://client1.mackystech.in';
  static String _apiBaseUrl = 'https://client1.mackystech.in/api';

  static String get apiBaseUrl => _apiBaseUrl;
  static String get serverBaseUrl => _serverBaseUrl;
  static String get environment => _environment;

  static const String envKey = 'app_environment_override';

  static void setEnvironment(String env) {
    _environment = env;
    switch (env) {
      case 'staging':
        _serverBaseUrl = 'https://staging-api.cozyfood.com';
        _apiBaseUrl = 'https://staging-api.cozyfood.com/api';
        break;
      case 'production':
        _serverBaseUrl = 'https://api.cozyfood.com';
        _apiBaseUrl = 'https://api.cozyfood.com/api';
        break;
      case 'local':
      default:
        _serverBaseUrl = const String.fromEnvironment('LOCAL_URL', defaultValue: 'https://client1.mackystech.in');
        _apiBaseUrl = '$_serverBaseUrl/api';
        break;
    }
  }

  // Auth API Endpoints
  static const String sendOtpEndpoint = '/restaurant/send-otp';
  static const String verifyOtpEndpoint = '/restaurant/verify-otp';
  static const String loginEndpoint = '/restaurant/login';
  static const String logoutEndpoint = '/restaurant/logout';
  static const String logoutAllEndpoint = '/restaurant/logout-all';
  static const String refreshTokenEndpoint = '/restaurant/refresh-token';
  static const String profileEndpoint = '/restaurant/profile';
  static const String statusEndpoint = '/restaurant/status';

  // Local Storage Keys
  static const String tokenKey = 'restaurant_jwt_token';
  static const String refreshTokenKey = 'restaurant_refresh_token';
  static const String ownerIdKey = 'owner_id';
  static const String ownerPhoneKey = 'owner_phone';
  static const String ownerEmailKey = 'owner_email';
  static const String ownerNameKey = 'owner_name';
  static const String restaurantIdKey = 'restaurant_id';
  static const String restaurantNameKey = 'restaurant_name';
  static const String restaurantLogoKey = 'restaurant_logo';
  static const String approvalStatusKey = 'approval_status';
  static const String deviceTokenKey = 'device_token';
  static const String restaurantLatitudeKey = 'restaurant_latitude';
  static const String restaurantLongitudeKey = 'restaurant_longitude';
  static const String themeKey = 'theme_preference_key';
  static const String localizationKey = 'locale_preference_key';

  // Hive Box Names
  static const String cacheBoxName = 'cozi_partner_cache';

  // Helper to resolve image paths to full URLs
  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) {
      if (path.contains('localhost:') || path.contains('127.0.0.1:')) {
        final incomingUri = Uri.parse(path);
        return path.replaceFirst('${incomingUri.scheme}://${incomingUri.host}:${incomingUri.port}', serverBaseUrl);
      }
      return path;
    }
    
    final cleanPath = path.startsWith('/') ? path : '/$path';
    if (cleanPath.startsWith('/storage/')) {
      return '$serverBaseUrl$cleanPath';
    }
    if (cleanPath.startsWith('/uploads/')) {
      return '$serverBaseUrl/storage$cleanPath';
    }
    return '$serverBaseUrl/storage$cleanPath';
  }
}
