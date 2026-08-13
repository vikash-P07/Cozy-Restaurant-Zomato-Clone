import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  pendingApproval,
  rejected,
  suspended,
  otpSent,
  error,
}

class AuthState {
  final AuthStatus status;
  final String? message;
  final String? otpExpiry;
  final String? otpCode; // Simulated OTP returned in response body
  final Map<String, dynamic>? userProfile;

  AuthState({
    required this.status,
    this.message,
    this.otpExpiry,
    this.otpCode,
    this.userProfile,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? message,
    String? otpExpiry,
    String? otpCode,
    Map<String, dynamic>? userProfile,
  }) {
    return AuthState(
      status: status ?? this.status,
      message: message ?? this.message,
      otpExpiry: otpExpiry ?? this.otpExpiry,
      otpCode: otpCode ?? this.otpCode,
      userProfile: userProfile ?? this.userProfile,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final StorageService _storageService;

  AuthNotifier(this._repository, this._storageService)
      : super(AuthState(status: AuthStatus.initial));

  Future<void> loginWithEmail(String email, String password, {String? deviceToken}) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final response = await _repository.loginEmail(email, password, deviceToken);
      if (response.data['status'] == true) {
        final data = response.data['data'];
        final token = data['token'];
        final refreshToken = data['refresh_token'];
        final user = data['user'];

        await _storageService.saveToken(token);
        if (refreshToken != null) {
          await _storageService.setString('refresh_token', refreshToken);
        }

        state = state.copyWith(
          status: AuthStatus.authenticated,
          userProfile: user,
          message: 'Login successful',
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          message: response.data['message'] ?? 'Login failed',
        );
      }
    } on DioException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        message: 'An unexpected error occurred',
      );
    }
  }

  Future<void> loginWithMobile(String phone, {String? deviceToken}) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final response = await _repository.loginMobile(phone, deviceToken);
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          status: AuthStatus.otpSent,
          otpExpiry: data['otp_expiry'],
          otpCode: data['otp'],
          message: 'OTP sent successfully',
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          message: response.data['message'] ?? 'Failed to send OTP',
        );
      }
    } on DioException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        message: 'An unexpected error occurred',
      );
    }
  }

  Future<void> verifyOtp(String phone, String otp, {String? deviceToken}) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final response = await _repository.verifyOtp(phone, otp, deviceToken);
      if (response.data['status'] == true) {
        final data = response.data['data'];
        final token = data['token'];
        final refreshToken = data['refresh_token'];
        final user = data['user'];

        await _storageService.saveToken(token);
        if (refreshToken != null) {
          await _storageService.setString('refresh_token', refreshToken);
        }

        state = state.copyWith(
          status: AuthStatus.authenticated,
          userProfile: user,
          message: 'OTP verified successfully',
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          message: response.data['message'] ?? 'Invalid OTP',
        );
      }
    } on DioException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        message: 'An unexpected error occurred',
      );
    }
  }

  Future<void> sendOtp(String phone) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final response = await _repository.sendOtp(phone);
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          status: AuthStatus.otpSent,
          otpExpiry: data['otp_expiry'],
          otpCode: data['otp'],
          message: 'OTP sent successfully',
        );
      }
    } on DioException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, message: 'Failed to send OTP');
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final response = await _repository.forgotPassword(email);
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          status: AuthStatus.otpSent,
          otpExpiry: data['otp_expiry'],
          otpCode: data['otp'],
          message: 'OTP sent successfully',
        );
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, message: 'Failed to send OTP');
      return false;
    }
  }

  Future<bool> resetPassword(String email, String otp, String password, String confirmPassword) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final response = await _repository.resetPassword(email, otp, password, confirmPassword);
      if (response.data['status'] == true) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          message: 'Password reset successfully',
        );
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, message: 'Failed to reset password');
      return false;
    }
  }

  Future<void> checkSession() async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final response = await _repository.getProfile();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        final user = data['user'];
        final rider = data['rider'];

        // Verify status
        if (rider != null) {
          if (rider['status'] == 'Suspended') {
            state = state.copyWith(status: AuthStatus.suspended, message: 'Account is Suspended.');
            return;
          }
          if (rider['kyc_status'] == 'Pending') {
            state = state.copyWith(status: AuthStatus.pendingApproval, message: 'Account Pending Approval.');
            return;
          }
          if (rider['kyc_status'] == 'Flagged' || rider['status'] == 'Rejected') {
            state = state.copyWith(status: AuthStatus.rejected, message: 'Account Rejected.');
            return;
          }
        }

        state = state.copyWith(
          status: AuthStatus.authenticated,
          userProfile: user,
        );
      } else {
        await logout();
      }
    } on DioException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {}
    await _storageService.deleteToken();
    await _storageService.clearAll();
    state = state.copyWith(status: AuthStatus.unauthenticated, userProfile: null);
  }

  Future<void> logoutAll() async {
    try {
      await _repository.logoutAll();
    } catch (_) {}
    await _storageService.deleteToken();
    await _storageService.clearAll();
    state = state.copyWith(status: AuthStatus.unauthenticated, userProfile: null);
  }

  void _handleAuthError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    final message = data != null && data is Map ? data['message'] : null;

    switch (statusCode) {
      case 401:
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          message: message ?? 'Unauthorized: Invalid credentials',
        );
        break;
      case 403:
        state = state.copyWith(
          status: AuthStatus.suspended,
          message: message ?? 'Rider account is Suspended/Blocked.',
        );
        break;
      case 409:
        state = state.copyWith(
          status: AuthStatus.pendingApproval,
          message: message ?? 'Rider registration is Pending Approval.',
        );
        break;
      case 423:
        state = state.copyWith(
          status: AuthStatus.rejected,
          message: message ?? 'Rider registration has been Rejected.',
        );
        break;
      case 444:
        state = state.copyWith(
          status: AuthStatus.error,
          message: message ?? 'Rider phone number not registered.',
        );
        break;
      default:
        state = state.copyWith(
          status: AuthStatus.error,
          message: message ?? 'Connection / Network error',
        );
        break;
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final storage = ref.watch(storageServiceProvider);
  return AuthNotifier(repository, storage);
});
