import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../data/auth_repository.dart';
import '../data/user_model.dart';

// Providers for dependencies
final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return AuthRepository(dioClient);
});

// AuthState representation
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

// AuthNotifier for state mutation
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(AuthState()) {
    checkActiveSession();
  }

  Future<void> checkActiveSession() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _repository.getActiveUser();
      if (user != null) {
        state = AuthState(user: user, isAuthenticated: true);
      } else {
        state = AuthState(isAuthenticated: false);
      }
    } catch (e) {
      state = AuthState(errorMessage: e.toString());
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.login(email, password);
      state = AuthState(user: user, isAuthenticated: true);
    } catch (e) {
      state = AuthState(errorMessage: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      state = AuthState(user: user, isAuthenticated: true);
    } catch (e) {
      state = AuthState(errorMessage: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> googleLogin({
    required String googleId,
    required String email,
    required String name,
    String? profilePhoto,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.googleLogin(
        googleId: googleId,
        email: email,
        name: name,
        profilePhoto: profilePhoto,
      );
      state = AuthState(user: user, isAuthenticated: true);
    } catch (e) {
      state = AuthState(errorMessage: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> appleLogin({
    required String appleId,
    required String email,
    required String name,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.appleLogin(
        appleId: appleId,
        email: email,
        name: name,
      );
      state = AuthState(user: user, isAuthenticated: true);
    } catch (e) {
      state = AuthState(errorMessage: e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> guestLogin() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.guestLogin();
      state = AuthState(user: user, isAuthenticated: true);
    } catch (e) {
      state = AuthState(errorMessage: e.toString());
    }
  }

  Future<String?> sendOtp({String? email, String? phone}) async {
    try {
      return await _repository.sendOtp(email: email, phone: phone);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return null;
    }
  }

  Future<bool> verifyOtp({String? email, String? phone, required String otp}) async {
    try {
      return await _repository.verifyOtp(email: email, phone: phone, otp: otp);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> resetPassword({
    String? email,
    String? phone,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      return await _repository.resetPassword(
        email: email,
        phone: phone,
        password: password,
        confirmPassword: confirmPassword,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _repository.logout();
    state = AuthState(isAuthenticated: false);
  }

  Future<void> logoutAll() async {
    state = state.copyWith(isLoading: true);
    await _repository.logoutAll();
    state = AuthState(isAuthenticated: false);
  }

  Future<void> deleteAccount() async {
    state = state.copyWith(isLoading: true);
    await _repository.deleteAccount();
    state = AuthState(isAuthenticated: false);
  }

  Future<void> updateProfile({required String name, required String email, required String phone}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final updatedUser = await _repository.updateProfile(name: name, email: email, phone: phone);
      state = AuthState(user: updatedUser, isAuthenticated: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString().replaceAll('Exception: ', ''));
      rethrow;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.read(authRepositoryProvider);
  return AuthNotifier(repo);
});
