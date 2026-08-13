import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/cache/hive_cache_manager.dart';
import '../../../core/config/constants.dart';
import '../../../core/network/dio_client.dart';
import 'user_model.dart';

class AuthRepository {
  final DioClient _dioClient;
  final _secureStorage = const FlutterSecureStorage();

  AuthRepository(this._dioClient);

  // Authenticate user
  Future<UserModel> login(String email, String password, {String? deviceToken}) async {
    try {
      final response = await _dioClient.post(
        AppConstants.loginEndpoint,
        data: {
          'email_or_phone': email,
          'email': email,
          'password': password,
          'device_token': deviceToken,
        },
      );

      final token = response.data['data']['token'] as String;
      final refreshToken = response.data['data']['refresh_token'] as String;
      final userData = response.data['data']['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      // Save session info
      await _secureStorage.write(key: AppConstants.tokenKey, value: token);
      await _secureStorage.write(key: 'refresh_token', value: refreshToken);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.userIdKey, user.id);
      await prefs.setString(AppConstants.userNameKey, user.name);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      await prefs.setString(AppConstants.userPhoneKey, user.phone);
      await prefs.setBool('is_guest', false);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Register new user
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? countryCode,
    String? deviceToken,
  }) async {
    try {
      final response = await _dioClient.post(
        AppConstants.registerEndpoint,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'country_code': countryCode ?? '+91',
          'password': password,
          'device_token': deviceToken,
        },
      );

      final token = response.data['data']['token'] as String;
      final refreshToken = response.data['data']['refresh_token'] as String;
      final userData = response.data['data']['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      // Save session info
      await _secureStorage.write(key: AppConstants.tokenKey, value: token);
      await _secureStorage.write(key: 'refresh_token', value: refreshToken);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.userIdKey, user.id);
      await prefs.setString(AppConstants.userNameKey, user.name);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      await prefs.setString(AppConstants.userPhoneKey, user.phone);
      await prefs.setBool('is_guest', false);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Google Login
  Future<UserModel> googleLogin({
    required String googleId,
    required String email,
    required String name,
    String? profilePhoto,
    String? deviceToken,
  }) async {
    try {
      final response = await _dioClient.post(
        AppConstants.googleLoginEndpoint,
        data: {
          'google_id': googleId,
          'email': email,
          'name': name,
          'profile_photo': profilePhoto,
          'device_token': deviceToken,
        },
      );

      final token = response.data['data']['token'] as String;
      final refreshToken = response.data['data']['refresh_token'] as String;
      final userData = response.data['data']['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      await _secureStorage.write(key: AppConstants.tokenKey, value: token);
      await _secureStorage.write(key: 'refresh_token', value: refreshToken);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.userIdKey, user.id);
      await prefs.setString(AppConstants.userNameKey, user.name);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      await prefs.setString(AppConstants.userPhoneKey, user.phone);
      await prefs.setBool('is_guest', false);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Apple Login
  Future<UserModel> appleLogin({
    required String appleId,
    required String email,
    required String name,
    String? deviceToken,
  }) async {
    try {
      final response = await _dioClient.post(
        AppConstants.appleLoginEndpoint,
        data: {
          'apple_id': appleId,
          'email': email,
          'name': name,
          'device_token': deviceToken,
        },
      );

      final token = response.data['data']['token'] as String;
      final refreshToken = response.data['data']['refresh_token'] as String;
      final userData = response.data['data']['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      await _secureStorage.write(key: AppConstants.tokenKey, value: token);
      await _secureStorage.write(key: 'refresh_token', value: refreshToken);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.userIdKey, user.id);
      await prefs.setString(AppConstants.userNameKey, user.name);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      await prefs.setString(AppConstants.userPhoneKey, user.phone);
      await prefs.setBool('is_guest', false);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Guest Login
  Future<UserModel> guestLogin() async {
    final user = UserModel(
      id: -1,
      name: 'Guest User',
      email: 'guest@cozyfood.com',
      phone: '0000000000',
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.userIdKey, user.id);
    await prefs.setString(AppConstants.userNameKey, user.name);
    await prefs.setString(AppConstants.userEmailKey, user.email);
    await prefs.setString(AppConstants.userPhoneKey, user.phone);
    await prefs.setBool('is_guest', true);

    await _secureStorage.delete(key: AppConstants.tokenKey);
    await _secureStorage.delete(key: 'refresh_token');

    return user;
  }

  // OTP Verification
  Future<String> sendOtp({String? email, String? phone}) async {
    try {
      final response = await _dioClient.post(
        AppConstants.sendOtpEndpoint,
        data: {
          'email': ?email,
          'phone': ?phone,
        },
      );
      return response.data['data']['otp_expiry'] as String;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> verifyOtp({String? email, String? phone, required String otp}) async {
    try {
      final response = await _dioClient.post(
        AppConstants.verifyOtpEndpoint,
        data: {
          'email': ?email,
          'phone': ?phone,
          'otp': otp,
        },
      );
      return response.data['data']['verified'] as bool? ?? false;
    } catch (e) {
      rethrow;
    }
  }

  Future<String> resendOtp({String? email, String? phone}) async {
    try {
      final response = await _dioClient.post(
        AppConstants.resendOtpEndpoint,
        data: {
          'email': ?email,
          'phone': ?phone,
        },
      );
      return response.data['data']['otp_expiry'] as String;
    } catch (e) {
      rethrow;
    }
  }

  // Forgot Password
  Future<String> forgotPassword({String? email, String? phone}) async {
    try {
      final response = await _dioClient.post(
        AppConstants.forgotPasswordEndpoint,
        data: {
          'email': ?email,
          'phone': ?phone,
        },
      );
      return response.data['data']['otp_expiry'] as String;
    } catch (e) {
      rethrow;
    }
  }

  // Reset Password
  Future<bool> resetPassword({
    String? email,
    String? phone,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dioClient.post(
        AppConstants.resetPasswordEndpoint,
        data: {
          'email': ?email,
          'phone': ?phone,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );
      return response.data['data']['reset'] as bool? ?? false;
    } catch (e) {
      rethrow;
    }
  }

  // Get active session
  Future<UserModel?> getActiveUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isGuest = prefs.getBool('is_guest') ?? false;
    
    if (isGuest) {
      return UserModel(
        id: -1,
        name: 'Guest User',
        email: 'guest@cozyfood.com',
        phone: '0000000000',
      );
    }

    final token = await _secureStorage.read(key: AppConstants.tokenKey);
    if (token == null) return null;

    final id = prefs.getInt(AppConstants.userIdKey);
    final name = prefs.getString(AppConstants.userNameKey);
    final email = prefs.getString(AppConstants.userEmailKey);
    final phone = prefs.getString(AppConstants.userPhoneKey);

    if (id != null && name != null && email != null && phone != null) {
      return UserModel(id: id, name: name, email: email, phone: phone);
    }
    return null;
  }

  // Clear session
  Future<void> logout() async {
    try {
      await _dioClient.post(AppConstants.logoutEndpoint);
    } catch (_) {}
    
    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await HiveCacheManager.clearAll();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  // Logout All Devices
  Future<void> logoutAll() async {
    try {
      await _dioClient.post(AppConstants.logoutAllEndpoint);
    } catch (_) {}

    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await HiveCacheManager.clearAll();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  // Delete Account
  Future<void> deleteAccount() async {
    try {
      await _dioClient.delete(AppConstants.deleteAccountEndpoint);
    } catch (_) {}

    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await HiveCacheManager.clearAll();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  Future<UserModel> updateProfile({required String name, required String email, required String phone}) async {
    try {
      final response = await _dioClient.put(
        '/auth/profile',
        data: {
          'name': name,
          'email': email,
          'phone': phone,
        },
      );

      final userData = response.data['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userNameKey, user.name);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      await prefs.setString(AppConstants.userPhoneKey, user.phone);

      return user;
    } catch (e) {
      rethrow;
    }
  }
}
