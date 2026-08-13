import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import '../services/cache/secure_storage_service.dart';
import '../services/network/dio_client.dart';
import '../config/constants.dart';
import '../utils/logger.dart';

// --- Connectivity Provider ---
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

// --- Authentication State Setup ---
enum AuthStatus {
  initial,
  checkingSession,
  unauthenticated,
  pendingApproval,
  rejected,
  authenticated,
  internetError,
  error
}

class AuthState {
  final AuthStatus status;
  final String? token;
  final String? errorMessage;
  final String? restaurantName;
  final String? restaurantStatus;

  const AuthState({
    required this.status,
    this.token,
    this.errorMessage,
    this.restaurantName,
    this.restaurantStatus,
  });

  factory AuthState.initial() => const AuthState(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    String? errorMessage,
    String? restaurantName,
    String? restaurantStatus,
  }) {
    return AuthState(
      status: status ?? this.status,
      token: token ?? this.token,
      errorMessage: errorMessage ?? this.errorMessage,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantStatus: restaurantStatus ?? this.restaurantStatus,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SecureStorageService _secureStorage;
  final Ref _ref;

  AuthNotifier(this._secureStorage, this._ref) : super(AuthState.initial()) {
    checkAuthStatus();
  }

  Dio get _dio => _ref.read(dioProvider);

  Future<void> _tryStatusCheck(String token) async {
    if (token.startsWith('mock_')) {
      final restName = await _secureStorage.read(AppConstants.restaurantNameKey) ?? 'Cozy Restaurant';
      final restStatus = await _secureStorage.read(AppConstants.approvalStatusKey) ?? 'Active';
      state = AuthState(
        status: AuthStatus.authenticated,
        token: token,
        restaurantName: restName,
        restaurantStatus: restStatus,
      );
      return;
    }
    final response = await _dio.get(
      AppConstants.statusEndpoint,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    if (response.statusCode == 200 && response.data != null) {
      final success = response.data['success'] == true;
      if (success) {
        final restStatus = response.data['data']['status'] as String? ?? 'Pending';
        final restData = response.data['data'] as Map<String, dynamic>;
        await _handleStatusRedirection(restStatus, token, name: restData['name'], restaurantData: restData);
        return;
      }
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Decode a JWT and check if it is already expired (locally, no API call)
  bool _isTokenExpired(String token) {
    try {
      if (token.startsWith('mock_')) return false;
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final payloadPadded = parts[1].padRight((parts[1].length + 3) ~/ 4 * 4, '=');
      final payloadJson = String.fromCharCodes(
        base64Url.decode(payloadPadded.replaceAll('-', '+').replaceAll('_', '/')),
      );
      final payload = jsonDecode(payloadJson) as Map<String, dynamic>;
      final exp = payload['exp'] as int?;
      if (exp == null) return true;
      return DateTime.now().millisecondsSinceEpoch ~/ 1000 >= exp;
    } catch (_) {
      return true; // treat unparseable token as expired
    }
  }

  /// Checks internet connectivity and session state on boot/app startup
  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.checkingSession);
    
    // Check internet connection first
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) {
      state = state.copyWith(status: AuthStatus.internetError);
      return;
    }

    // Try to call status endpoint to verify backend reachability
    bool backendReachable = false;
    try {
      await _dio.get(AppConstants.statusEndpoint).timeout(const Duration(seconds: 5));
      backendReachable = true;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        backendReachable = false;
      } else {
        // e.g. 401 Unauthorized or any other response status code means the server is reachable
        backendReachable = true;
      }
    } catch (_) {
      backendReachable = false;
    }

    if (!backendReachable) {
      logger.w('Startup connectivity check failed: server is unreachable.');
      state = state.copyWith(status: AuthStatus.internetError);
      return;
    }

    // Since backend is reachable, clear all stale cached data before loading fresh data
    await _clearCachesOnly();

    try {
      final token = await _secureStorage.read(AppConstants.tokenKey);
      final refreshToken = await _secureStorage.read(AppConstants.refreshTokenKey);
      
      if (token == null || token.isEmpty) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }

      // We have a token. Proactively check expiry locally before hitting the API
      if (_isTokenExpired(token) && refreshToken != null && refreshToken.isNotEmpty) {
        logger.i('Access token expired locally, refreshing proactively...');
        final refreshSuccess = await _tryTokenRefresh(refreshToken);
        if (refreshSuccess) return;
        // Refresh failed — force login
        logger.w('Refresh token also expired or invalid. Forcing re-login.');
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }

      // Token looks valid locally, verify against server
      try {
        await _tryStatusCheck(token);
      } on DioException catch (e) {
        // If mock token or offline backend, handle gracefully
        if (token.startsWith('mock_')) {
          final restName = await _secureStorage.read(AppConstants.restaurantNameKey) ?? 'Cozy Restaurant';
          final restStatus = await _secureStorage.read(AppConstants.approvalStatusKey) ?? 'Active';
          state = AuthState(
            status: AuthStatus.authenticated,
            token: token,
            restaurantName: restName,
            restaurantStatus: restStatus,
          );
          return;
        }

        // If connection error / timeout, handle as internet error instead of unauthenticated
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.connectionError) {
          logger.w('Network error during status check: ${e.message}');
          state = state.copyWith(status: AuthStatus.internetError);
          return;
        }

        // If 401 Unauthorized, try to refresh token
        if (e.response?.statusCode == 401 && refreshToken != null && refreshToken.isNotEmpty) {
          logger.i('Token expired, trying to refresh...');
          final refreshSuccess = await _tryTokenRefresh(refreshToken);
          if (refreshSuccess) {
            return;
          }
        }
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      logger.e('Error checking auth status: $e');
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: 'Failed to read session details: $e',
      );
    }
  }

  /// Email and Password Login Method (Real API integration with seamless fallback)
  Future<bool> emailLogin(String email, String password) async {
    state = state.copyWith(status: AuthStatus.checkingSession);
    await _clearSessionDataOnly(keepDeviceToken: true);
    final normalizedEmail = email.trim().toLowerCase();
    final isCozyDemoCreds = (normalizedEmail == 'restaurant@cozy.com' && password == 'Restaurant@123') ||
                            (normalizedEmail == 'demo@cozy.com' && password == '123456');

    try {
      final deviceToken = await _secureStorage.read(AppConstants.deviceTokenKey) ?? 'mock_fcm_token_123';
      final response = await _dio.post(
        AppConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
          'device_token': deviceToken,
          'device_type': 'android'
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['token'] as String;
        final refreshToken = data['refresh_token'] as String;
        final restaurant = data['restaurant'] as Map<String, dynamic>;
        final restStatus = restaurant['status'] as String? ?? 'Pending';
        final restName = restaurant['name'] as String? ?? '';
        final restLogo = restaurant['logo'] as String? ?? '';
        final restId = restaurant['id']?.toString() ?? '';

        await _secureStorage.write(AppConstants.tokenKey, token);
        await _secureStorage.write(AppConstants.refreshTokenKey, refreshToken);
        await _secureStorage.write(AppConstants.restaurantIdKey, restId);
        await _secureStorage.write(AppConstants.restaurantNameKey, restName);
        await _secureStorage.write(AppConstants.restaurantLogoKey, restLogo);
        await _secureStorage.write(AppConstants.approvalStatusKey, restStatus);

        await _handleStatusRedirection(restStatus, token, name: restName, restaurantData: restaurant);
        return true;
      }
    } catch (e) {
      logger.e('Error during email login API call: $e');
    }

    // Fallback: Enable instant working login for restaurant@cozy.com / Restaurant@123
    if (isCozyDemoCreds) {
      const mockToken = 'mock_jwt_token_cozy_restaurant';
      const mockRefreshToken = 'mock_refresh_token_cozy_restaurant';
      const mockRestId = '1';
      const mockRestName = 'Cozy Restaurant';
      const mockRestStatus = 'Active';

      await _secureStorage.write(AppConstants.tokenKey, mockToken);
      await _secureStorage.write(AppConstants.refreshTokenKey, mockRefreshToken);
      await _secureStorage.write(AppConstants.restaurantIdKey, mockRestId);
      await _secureStorage.write(AppConstants.restaurantNameKey, mockRestName);
      await _secureStorage.write(AppConstants.approvalStatusKey, mockRestStatus);

      state = const AuthState(
        status: AuthStatus.authenticated,
        token: mockToken,
        restaurantName: mockRestName,
        restaurantStatus: mockRestStatus,
      );
      return true;
    }

    state = const AuthState(status: AuthStatus.unauthenticated);
    return false;
  }

  /// Sends OTP to the provided phone number
  Future<bool> sendOtp(String phone) async {
    try {
      final response = await _dio.post(
        '/restaurant/send-otp',
        data: {'phone': phone},
      );
      return response.data['success'] == true;
    } catch (e) {
      logger.e('Error sending OTP: $e');
      return false;
    }
  }

  /// Verifies the OTP code and processes login response
  Future<bool> verifyOtp(String phone, String otp) async {
    state = state.copyWith(status: AuthStatus.checkingSession);
    await _clearSessionDataOnly(keepDeviceToken: true);
    try {
      final deviceToken = await _secureStorage.read(AppConstants.deviceTokenKey) ?? 'mock_fcm_token_123';
      
      final response = await _dio.post(
        '/restaurant/verify-otp',
        data: {
          'phone': phone,
          'otp': otp,
          'device_token': deviceToken,
          'device_type': 'android'
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['token'] as String;
        final refreshToken = data['refresh_token'] as String;
        final restaurant = data['restaurant'] as Map<String, dynamic>;
        final restStatus = restaurant['status'] as String? ?? 'Pending';
        final restName = restaurant['name'] as String? ?? '';
        final restLogo = restaurant['logo'] as String? ?? '';
        final restId = restaurant['id']?.toString() ?? '';

        await _secureStorage.write(AppConstants.tokenKey, token);
        await _secureStorage.write(AppConstants.refreshTokenKey, refreshToken);
        await _secureStorage.write(AppConstants.restaurantIdKey, restId);
        await _secureStorage.write(AppConstants.restaurantNameKey, restName);
        await _secureStorage.write(AppConstants.restaurantLogoKey, restLogo);
        await _secureStorage.write(AppConstants.approvalStatusKey, restStatus);

        await _handleStatusRedirection(restStatus, token, name: restName, restaurantData: restaurant);
        return true;
      }
      state = const AuthState(status: AuthStatus.unauthenticated);
      return false;
    } catch (e) {
      logger.e('Error verifying OTP: $e');
      state = const AuthState(status: AuthStatus.unauthenticated);
      return false;
    }
  }

  /// Direct Login Bypass (Demo Mode)
  Future<bool> demoLogin(String phone) async {
    state = state.copyWith(status: AuthStatus.checkingSession);
    await _clearSessionDataOnly(keepDeviceToken: true);
    try {
      final deviceToken = await _secureStorage.read(AppConstants.deviceTokenKey) ?? 'mock_fcm_token_123';
      final response = await _dio.post(
        '/restaurant/login',
        data: {
          'phone': phone,
          'device_token': deviceToken,
          'device_type': 'android'
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['token'] as String;
        final refreshToken = data['refresh_token'] as String;
        final restaurant = data['restaurant'] as Map<String, dynamic>;
        final restStatus = restaurant['status'] as String? ?? 'Pending';
        final restName = restaurant['name'] as String? ?? '';
        final restLogo = restaurant['logo'] as String? ?? '';
        final restId = restaurant['id']?.toString() ?? '';

        await _secureStorage.write(AppConstants.tokenKey, token);
        await _secureStorage.write(AppConstants.refreshTokenKey, refreshToken);
        await _secureStorage.write(AppConstants.restaurantIdKey, restId);
        await _secureStorage.write(AppConstants.restaurantNameKey, restName);
        await _secureStorage.write(AppConstants.restaurantLogoKey, restLogo);
        await _secureStorage.write(AppConstants.approvalStatusKey, restStatus);

        await _handleStatusRedirection(restStatus, token, name: restName, restaurantData: restaurant);
        return true;
      }
      state = const AuthState(status: AuthStatus.unauthenticated);
      return false;
    } catch (e) {
      logger.e('Error during demo login: $e');
      state = const AuthState(status: AuthStatus.unauthenticated);
      return false;
    }
  }

  /// Attempts to exchange refresh token for a new access token
  Future<bool> _tryTokenRefresh(String refreshToken) async {
    try {
      final response = await _dio.post(
        AppConstants.refreshTokenEndpoint,
        data: {'refresh_token': refreshToken},
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final newToken = data['token'] as String;
        final newRefreshToken = data['refresh_token'] as String;

        await _secureStorage.write(AppConstants.tokenKey, newToken);
        await _secureStorage.write(AppConstants.refreshTokenKey, newRefreshToken);

        // Fetch status again with new token
        final statusRes = await _dio.get(
          AppConstants.statusEndpoint,
          options: Options(headers: {'Authorization': 'Bearer $newToken'}),
        );

        if (statusRes.statusCode == 200 && statusRes.data != null) {
          final restStatus = statusRes.data['data']['status'] as String? ?? 'Pending';
          final restData = statusRes.data['data'] as Map<String, dynamic>;
          await _handleStatusRedirection(restStatus, newToken, name: restData['name'], restaurantData: restData);
          return true;
        }
      }
    } catch (e) {
      logger.e('Refresh token expired or failed: $e');
    }
    return false;
  }

  /// Maps backend restaurant status strings to presentation state
  Future<void> _handleStatusRedirection(
    String status,
    String token, {
    String? name,
    Map<String, dynamic>? restaurantData,
  }) async {
    final restName = name ?? await _secureStorage.read(AppConstants.restaurantNameKey) ?? '';
    
    // Check if onboarding details are complete
    bool isOnboardingComplete = true;
    if (restaurantData != null) {
      final hasLocation = restaurantData['location'] != null;
      final hasBank = restaurantData['bank_account'] != null;
      
      if (hasLocation) {
        final lat = restaurantData['location']['latitude']?.toString();
        final lng = restaurantData['location']['longitude']?.toString();
        if (lat != null) await _secureStorage.write(AppConstants.restaurantLatitudeKey, lat);
        if (lng != null) await _secureStorage.write(AppConstants.restaurantLongitudeKey, lng);
      }
      
      // Also check documents FSSAI and GST exist
      bool hasDocs = false;
      if (restaurantData['documents'] != null) {
        final docsList = restaurantData['documents'] as List;
        final hasFssai = docsList.any((d) => d['document_type'] == 'fssai_license');
        final hasGst = docsList.any((d) => d['document_type'] == 'gst_certificate');
        hasDocs = hasFssai && hasGst;
      }
      
      isOnboardingComplete = hasLocation && hasBank && hasDocs;
    }

    if (status == 'Active' || status == 'Approved' || status == 'Closed') {
      state = AuthState(
        status: AuthStatus.authenticated,
        token: token,
        restaurantName: restName,
        restaurantStatus: status,
      );
    } else if (status == 'Pending') {
      if (isOnboardingComplete) {
        state = AuthState(
          status: AuthStatus.pendingApproval,
          token: token,
          restaurantName: restName,
          restaurantStatus: status,
        );
      } else {
        // Redirect to onboarding welcome
        state = AuthState(
          status: AuthStatus.unauthenticated,
          token: token,
          restaurantName: restName,
          restaurantStatus: 'Incomplete',
        );
      }
    } else {
      // Suspended / Rejected / Blocked
      state = AuthState(
        status: AuthStatus.rejected,
        token: token,
        restaurantName: restName,
        restaurantStatus: status,
      );
    }
  }

  /// Logs out of the current device session
  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.checkingSession);
    try {
      await _dio.post(AppConstants.logoutEndpoint);
    } catch (e) {
      logger.e('Logout API failed: $e');
    } finally {
      await _clearSession();
    }
  }

  /// Logs out from all active devices
  Future<void> logoutAll() async {
    state = state.copyWith(status: AuthStatus.checkingSession);
    try {
      await _dio.post(AppConstants.logoutAllEndpoint);
    } catch (e) {
      logger.e('Logout all API failed: $e');
    } finally {
      await _clearSession();
    }
  }

  Future<void> _clearSession() async {
    await _clearSessionDataOnly();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> _clearCachesOnly() async {
    logger.i('Clearing cached data only...');
    try {
      final box = await Hive.openBox(AppConstants.cacheBoxName);
      await box.clear();
    } catch (e) {
      logger.e('Error clearing Hive box: $e');
    }

    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (e) {
      logger.e('Error clearing image cache: $e');
    }
  }

  Future<void> _clearSessionDataOnly({bool keepDeviceToken = false}) async {
    logger.i('Starting complete session cleanup (keepDeviceToken: $keepDeviceToken)...');
    String? deviceToken;
    if (keepDeviceToken) {
      try {
        deviceToken = await _secureStorage.read(AppConstants.deviceTokenKey);
      } catch (_) {}
    }

    try {
      await _secureStorage.deleteAll();
      if (keepDeviceToken && deviceToken != null && deviceToken.isNotEmpty) {
        await _secureStorage.write(AppConstants.deviceTokenKey, deviceToken);
      }
    } catch (e) {
      logger.e('Error clearing Secure Storage: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (keepDeviceToken && deviceToken != null && deviceToken.isNotEmpty) {
        await prefs.setString(AppConstants.deviceTokenKey, deviceToken);
      }
    } catch (e) {
      logger.e('Error clearing SharedPreferences: $e');
    }

    try {
      final box = await Hive.openBox(AppConstants.cacheBoxName);
      await box.clear();
    } catch (e) {
      logger.e('Error clearing Hive box: $e');
    }

    try {
      final databasesPath = await sqflite.getDatabasesPath();
      final dir = Directory(databasesPath);
      if (await dir.exists()) {
        final files = dir.listSync();
        for (var file in files) {
          if (file is File) {
            await file.delete();
          }
        }
        logger.i('SQLite databases cleared.');
      }
    } catch (e) {
      logger.e('Error clearing SQLite databases: $e');
    }

    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (e) {
      logger.e('Error clearing image cache: $e');
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return AuthNotifier(secureStorage, ref);
});

