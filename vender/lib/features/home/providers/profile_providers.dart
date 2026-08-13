import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/global_providers.dart';
import '../data/models/profile_models.dart';
import '../data/repositories/profile_repository.dart';

class ProfileState {
  final RestaurantProfileModel? profile;
  final bool isLoading;
  final String? errorMessage;

  ProfileState({
    this.profile,
    required this.isLoading,
    this.errorMessage,
  });

  ProfileState.initial()
      : profile = null,
        isLoading = true,
        errorMessage = null;

  ProfileState copyWith({
    RestaurantProfileModel? profile,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileRepository _repository;
  final Ref _ref;

  ProfileNotifier(this._repository, this._ref) : super(ProfileState.initial()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final data = await _repository.getProfile();
      if (data == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Profile returned empty. Tap Retry.',
        );
        return;
      }
      state = ProfileState(profile: data, isLoading: false);
    } on DioException catch (e) {
      // 401 = token expired → try refreshing session first
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        // checkAuthStatus will try token refresh internally
        await _ref.read(authProvider.notifier).checkAuthStatus();
        // Try once more after refresh attempt
        try {
          final data = await _repository.getProfile();
          if (data != null) {
            state = ProfileState(profile: data, isLoading: false);
            return;
          }
        } catch (_) {}
        // If still failing, session is truly expired
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Session expired. Please log in again.',
        );
        return;
      }

      // Connection/network error
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'No internet connection. Check Wi-Fi and tap Retry.',
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Server error (${e.response?.statusCode ?? 'offline'}). Tap Retry.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load profile. Tap Retry.',
      );
    }
  }


  /// Update Profile details
  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      final updated = await _repository.updateProfile(data);
      state = state.copyWith(profile: updated);
    } catch (e) {
      rethrow;
    }
  }

  /// Update Location coordinates and radius
  Future<void> updateLocation(double lat, double lng, String address, {String? city, String? pincode, double? radius}) async {
    try {
      final locationData = {
        'latitude': lat,
        'longitude': lng,
        'address': address,
        'city': city,
        'pincode': pincode,
        'delivery_radius': radius ?? 5.00,
      };
      final loc = await _repository.updateLocation(locationData);
      
      // Update local state model
      if (state.profile != null) {
        final current = state.profile!;
        final updatedProfile = RestaurantProfileModel(
          id: current.id,
          name: current.name,
          status: current.status,
          logo: current.logo,
          cuisineType: current.cuisineType,
          city: current.city,
          address: address,
          ownerName: current.ownerName,
          ownerPhone: current.ownerPhone,
          ownerEmail: current.ownerEmail,
          deliveryTime: current.deliveryTime,
          distance: current.distance,
          contactNumber: current.contactNumber,
          description: current.description,
          location: loc,
          bankAccount: current.bankAccount,
          documents: current.documents,
          images: current.images,
          settings: current.settings,
        );
        state = state.copyWith(profile: updatedProfile);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Update Bank Account details
  Future<void> updateBankAccount(String name, String accNumber, String ifsc, {String? bankName, String? upiId}) async {
    try {
      await _repository.updateBankDetails({
        'bank_account_name': name,
        'bank_account_number': accNumber,
        'bank_ifsc': ifsc,
        'bank_upi': upiId,
      });
      await loadProfile();
    } catch (e) {
      rethrow;
    }
  }

  /// Update Settings Preferences
  Future<void> updateSettings({
    bool? acceptOrders,
    bool? autoAccept,
    bool? notificationsEnabled,
    String? language,
    bool? darkMode,
    String? restaurantStatus,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (acceptOrders != null) data['accept_orders'] = acceptOrders;
      if (autoAccept != null) data['auto_accept'] = autoAccept;
      if (notificationsEnabled != null) data['notifications_enabled'] = notificationsEnabled;
      if (language != null) data['language'] = language;
      if (darkMode != null) data['dark_mode'] = darkMode;
      if (restaurantStatus != null) data['restaurant_status'] = restaurantStatus;

      final updatedSettings = await _repository.updateSettings(data);
      
      if (state.profile != null) {
        final current = state.profile!;
        final updatedProfile = RestaurantProfileModel(
          id: current.id,
          name: current.name,
          status: restaurantStatus ?? current.status,
          logo: current.logo,
          cuisineType: current.cuisineType,
          city: current.city,
          address: current.address,
          ownerName: current.ownerName,
          ownerPhone: current.ownerPhone,
          ownerEmail: current.ownerEmail,
          deliveryTime: current.deliveryTime,
          distance: current.distance,
          contactNumber: current.contactNumber,
          description: current.description,
          location: current.location,
          bankAccount: current.bankAccount,
          documents: current.documents,
          images: current.images,
          settings: updatedSettings,
        );
        state = state.copyWith(profile: updatedProfile);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Upload Logo Image
  Future<void> uploadLogo(String localPath) async {
    try {
      final url = await _repository.uploadLogo(localPath);
      if (state.profile != null) {
        final current = state.profile!;
        final updatedProfile = RestaurantProfileModel(
          id: current.id,
          name: current.name,
          status: current.status,
          logo: url,
          cuisineType: current.cuisineType,
          city: current.city,
          address: current.address,
          ownerName: current.ownerName,
          ownerPhone: current.ownerPhone,
          ownerEmail: current.ownerEmail,
          deliveryTime: current.deliveryTime,
          distance: current.distance,
          contactNumber: current.contactNumber,
          description: current.description,
          location: current.location,
          bankAccount: current.bankAccount,
          documents: current.documents,
          images: current.images,
          settings: current.settings,
        );
        state = state.copyWith(profile: updatedProfile);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Upload Cover Image
  Future<void> uploadCover(String localPath) async {
    try {
      await _repository.uploadCover(localPath);
      await loadProfile();
    } catch (e) {
      rethrow;
    }
  }

  /// Upload Gallery Images
  Future<void> uploadGallery(List<String> localPaths) async {
    try {
      await _repository.uploadGallery(localPaths);
      await loadProfile();
    } catch (e) {
      rethrow;
    }
  }

  /// Upload/Replace Documents
  Future<void> uploadDocuments(Map<String, String> documentFiles) async {
    try {
      await _repository.uploadDocuments(documentFiles);
      await loadProfile();
    } catch (e) {
      rethrow;
    }
  }

  /// Change Password
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      await _repository.changePassword(currentPassword, newPassword);
    } catch (e) {
      rethrow;
    }
  }

  /// Trigger Logout current device session
  Future<void> logout() async {
    await _ref.read(authProvider.notifier).logout();
  }

  /// Trigger Logout all sessions
  Future<void> logoutAll() async {
    await _ref.read(authProvider.notifier).logoutAll();
  }
}

final profileStateProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return ProfileNotifier(repo, ref);
});
