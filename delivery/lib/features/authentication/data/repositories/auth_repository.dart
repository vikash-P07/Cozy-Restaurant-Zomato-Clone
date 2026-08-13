import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class AuthRepository {
  final DioClient _dioClient;

  AuthRepository(this._dioClient);

  Future<Response> loginMobile(String phone, String? deviceToken) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/login/mobile',
        data: {
          'phone': phone,
          'device_token': ?deviceToken,
        },
      );
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository loginMobile error', error: e);
      rethrow;
    }
  }

  Future<Response> loginEmail(String email, String password, String? deviceToken) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/login/email',
        data: {
          'email': email,
          'password': password,
          'device_token': ?deviceToken,
        },
      );
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository loginEmail error', error: e);
      rethrow;
    }
  }

  Future<Response> sendOtp(String phone) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/send-otp',
        data: {'phone': phone},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository sendOtp error', error: e);
      rethrow;
    }
  }

  Future<Response> verifyOtp(String phone, String otp, String? deviceToken) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/verify-otp',
        data: {
          'phone': phone,
          'otp': otp,
          'device_token': ?deviceToken,
        },
      );
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository verifyOtp error', error: e);
      rethrow;
    }
  }

  Future<Response> forgotPassword(String email) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/forgot-password',
        data: {'email': email},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository forgotPassword error', error: e);
      rethrow;
    }
  }

  Future<Response> resetPassword(String email, String otp, String password, String confirmPassword) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/reset-password',
        data: {
          'email': email,
          'otp': otp,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository resetPassword error', error: e);
      rethrow;
    }
  }

  Future<Response> getProfile() async {
    try {
      final response = await _dioClient.dio.get('/rider/profile');
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository getProfile error', error: e);
      rethrow;
    }
  }

  Future<Response> logout() async {
    try {
      final response = await _dioClient.dio.post('/rider/logout');
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository logout error', error: e);
      rethrow;
    }
  }

  Future<Response> logoutAll() async {
    try {
      final response = await _dioClient.dio.post('/rider/logout-all');
      return response;
    } on DioException catch (e) {
      Logger.error('AuthRepository logoutAll error', error: e);
      rethrow;
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthRepository(dioClient);
});
