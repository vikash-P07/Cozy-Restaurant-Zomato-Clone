import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/profile_repository.dart';

enum ProfileStatus {
  initial,
  loading,
  loaded,
  error,
}

class ProfileState {
  final ProfileStatus status;
  final String? errorMessage;

  // Profile fields
  final int id;
  final String riderId;
  final String name;
  final String email;
  final String phone;
  final String avatar;
  final double rating;
  final String kycStatus;
  final String userStatus;
  final String address;

  // Vehicle details
  final Map<String, dynamic>? vehicle;

  // Document management
  final List<dynamic> documents;

  // FAQs
  final List<dynamic> faqs;

  // User Settings
  final Map<String, dynamic> notificationPreferences;
  final String language;
  final bool darkMode;
  final bool locationPermission;
  final bool biometricLogin;
  final Map<String, dynamic> privacySettings;

  ProfileState({
    required this.status,
    this.errorMessage,
    this.id = 0,
    this.riderId = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.avatar = '',
    this.rating = 0.0,
    this.kycStatus = 'Pending',
    this.userStatus = 'Active',
    this.address = '',
    this.vehicle,
    this.documents = const [],
    this.faqs = const [],
    this.notificationPreferences = const {'push': true},
    this.language = 'en',
    this.darkMode = false,
    this.locationPermission = true,
    this.biometricLogin = false,
    this.privacySettings = const {'share_data': true},
  });

  ProfileState copyWith({
    ProfileStatus? status,
    String? errorMessage,
    int? id,
    String? riderId,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    double? rating,
    String? kycStatus,
    String? userStatus,
    String? address,
    Map<String, dynamic>? vehicle,
    List<dynamic>? documents,
    List<dynamic>? faqs,
    Map<String, dynamic>? notificationPreferences,
    String? language,
    bool? darkMode,
    bool? locationPermission,
    bool? biometricLogin,
    Map<String, dynamic>? privacySettings,
  }) {
    return ProfileState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      id: id ?? this.id,
      riderId: riderId ?? this.riderId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      rating: rating ?? this.rating,
      kycStatus: kycStatus ?? this.kycStatus,
      userStatus: userStatus ?? this.userStatus,
      address: address ?? this.address,
      vehicle: vehicle ?? this.vehicle,
      documents: documents ?? this.documents,
      faqs: faqs ?? this.faqs,
      notificationPreferences: notificationPreferences ?? this.notificationPreferences,
      language: language ?? this.language,
      darkMode: darkMode ?? this.darkMode,
      locationPermission: locationPermission ?? this.locationPermission,
      biometricLogin: biometricLogin ?? this.biometricLogin,
      privacySettings: privacySettings ?? this.privacySettings,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileRepository _repository;

  ProfileNotifier(this._repository) : super(ProfileState(status: ProfileStatus.initial)) {
    loadAllProfileData();
  }

  Future<void> loadAllProfileData() async {
    state = state.copyWith(status: ProfileStatus.loading);
    try {
      await Future.wait([
        fetchProfile(),
        fetchDocuments(),
        fetchFaqs(),
      ]);
      state = state.copyWith(status: ProfileStatus.loaded);
    } catch (e) {
      state = state.copyWith(status: ProfileStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> fetchProfile() async {
    try {
      final response = await _repository.getProfile();
      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          id: data['id'],
          riderId: data['rider_id'],
          name: data['name'],
          email: data['email'],
          phone: data['phone'],
          avatar: data['avatar'],
          rating: double.tryParse(data['rating'].toString()) ?? 4.8,
          kycStatus: data['kyc_status'],
          userStatus: data['status'],
          address: data['address'] ?? '',
          vehicle: data['vehicle'],
        );
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchDocuments() async {
    try {
      final response = await _repository.getDocuments();
      if (response.data['status'] == true) {
        state = state.copyWith(documents: response.data['data']['documents'] ?? []);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<void> fetchFaqs() async {
    try {
      final response = await _repository.getFaqs();
      if (response.data['status'] == true) {
        state = state.copyWith(faqs: response.data['data']['faqs'] ?? []);
      }
    } catch (_) {
      rethrow;
    }
  }

  Future<bool> updatePersonalInfo({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    try {
      final response = await _repository.updateProfile({
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
      });
      if (response.data['status'] == true) {
        await fetchProfile();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> uploadProfilePhoto(String filePath) async {
    try {
      final response = await _repository.uploadPhoto(filePath);
      if (response.data['status'] == true) {
        await fetchProfile();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> uploadRiderDocument(String docType, String? docNumber, String filePath, String? expiryDate) async {
    try {
      final response = await _repository.uploadDocument(docType, docNumber, filePath, expiryDate);
      if (response.data['status'] == true) {
        await fetchDocuments();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateBankAccount({
    required String holderName,
    required String bankName,
    required String accountNo,
    required String ifsc,
    String? upiId,
  }) async {
    try {
      final response = await _repository.updateBankDetails({
        'account_holder_name': holderName,
        'bank_name': bankName,
        'account_number': accountNo,
        'ifsc_code': ifsc,
        'upi_id': upiId,
      });
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> togglePreference(String settingKey, bool val) async {
    if (settingKey == 'darkMode') {
      state = state.copyWith(darkMode: val);
    } else if (settingKey == 'location') {
      state = state.copyWith(locationPermission: val);
    } else if (settingKey == 'biometric') {
      state = state.copyWith(biometricLogin: val);
    }

    try {
      await _repository.updateSettings({
        'dark_mode': state.darkMode,
        'location_permission': state.locationPermission,
        'biometric_login': state.biometricLogin,
        'language': state.language,
      });
    } catch (_) {}
  }

  Future<bool> changePassword(String current, String newPass, String confirm) async {
    try {
      final response = await _repository.changePassword(current, newPass, confirm);
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> createSupportTicket(String subject, String desc, String priority) async {
    try {
      final response = await _repository.createTicket(subject, desc, priority);
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      final response = await _repository.logout();
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> logoutAll() async {
    try {
      final response = await _repository.logoutAll();
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestDeleteAccount() async {
    try {
      final response = await _repository.deleteAccount();
      return response.data['status'] == true;
    } catch (_) {
      return false;
    }
  }
}

final profileNotifierProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return ProfileNotifier(repository);
});
