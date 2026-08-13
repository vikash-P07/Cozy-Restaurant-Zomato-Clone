import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/repositories/registration_repository.dart';

enum RegistrationStatus {
  initial,
  loading,
  draft,
  submitting,
  submitted,
  pendingReview,
  rejected,
  error,
}

class RegistrationState {
  final RegistrationStatus status;
  final String? message;
  final int currentStep;
  
  // Registration data fields
  final String name;
  final String email;
  final String phone;
  final String password;
  final String vehicleType;
  final String vehicleNumber;
  final String drivingLicense;
  final String aadhaarNumber;
  final String bankAccount;
  final String bankName;
  final String bankIfsc;
  final String emergencyContact;
  
  // Address info
  final String addressLine1;
  final String addressLine2;
  final String city;
  final double? latitude;
  final double? longitude;

  // Documents (file paths)
  final String? profilePhotoPath;
  final String? licenseFrontPath;
  final String? licenseBackPath;
  final String? aadhaarFrontPath;
  final String? aadhaarBackPath;
  final String? rcPath;
  final String? insurancePath;
  final String? pucPath;
  final String? selfiePath;

  // Rejection Details
  final String? rejectionReason;

  RegistrationState({
    required this.status,
    this.message,
    this.currentStep = 0,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.vehicleType = 'bike',
    this.vehicleNumber = '',
    this.drivingLicense = '',
    this.aadhaarNumber = '',
    this.bankAccount = '',
    this.bankName = '',
    this.bankIfsc = '',
    this.emergencyContact = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.profilePhotoPath,
    this.licenseFrontPath,
    this.licenseBackPath,
    this.aadhaarFrontPath,
    this.aadhaarBackPath,
    this.rcPath,
    this.insurancePath,
    this.pucPath,
    this.selfiePath,
    this.rejectionReason,
  });

  RegistrationState copyWith({
    RegistrationStatus? status,
    String? message,
    int? currentStep,
    String? name,
    String? email,
    String? phone,
    String? password,
    String? vehicleType,
    String? vehicleNumber,
    String? drivingLicense,
    String? aadhaarNumber,
    String? bankAccount,
    String? bankName,
    String? bankIfsc,
    String? emergencyContact,
    String? addressLine1,
    String? addressLine2,
    String? city,
    double? latitude,
    double? longitude,
    String? profilePhotoPath,
    String? licenseFrontPath,
    String? licenseBackPath,
    String? aadhaarFrontPath,
    String? aadhaarBackPath,
    String? rcPath,
    String? insurancePath,
    String? pucPath,
    String? selfiePath,
    String? rejectionReason,
  }) {
    return RegistrationState(
      status: status ?? this.status,
      message: message ?? this.message,
      currentStep: currentStep ?? this.currentStep,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      drivingLicense: drivingLicense ?? this.drivingLicense,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      bankAccount: bankAccount ?? this.bankAccount,
      bankName: bankName ?? this.bankName,
      bankIfsc: bankIfsc ?? this.bankIfsc,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      licenseFrontPath: licenseFrontPath ?? this.licenseFrontPath,
      licenseBackPath: licenseBackPath ?? this.licenseBackPath,
      aadhaarFrontPath: aadhaarFrontPath ?? this.aadhaarFrontPath,
      aadhaarBackPath: aadhaarBackPath ?? this.aadhaarBackPath,
      rcPath: rcPath ?? this.rcPath,
      insurancePath: insurancePath ?? this.insurancePath,
      pucPath: pucPath ?? this.pucPath,
      selfiePath: selfiePath ?? this.selfiePath,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStep': currentStep,
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'drivingLicense': drivingLicense,
      'aadhaarNumber': aadhaarNumber,
      'bankAccount': bankAccount,
      'bankName': bankName,
      'bankIfsc': bankIfsc,
      'emergencyContact': emergencyContact,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'profilePhotoPath': profilePhotoPath,
      'licenseFrontPath': licenseFrontPath,
      'licenseBackPath': licenseBackPath,
      'aadhaarFrontPath': aadhaarFrontPath,
      'aadhaarBackPath': aadhaarBackPath,
      'rcPath': rcPath,
      'insurancePath': insurancePath,
      'pucPath': pucPath,
      'selfiePath': selfiePath,
    };
  }

  factory RegistrationState.fromJson(Map<String, dynamic> json) {
    return RegistrationState(
      status: RegistrationStatus.draft,
      currentStep: json['currentStep'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'] ?? '',
      vehicleType: json['vehicleType'] ?? 'bike',
      vehicleNumber: json['vehicleNumber'] ?? '',
      drivingLicense: json['drivingLicense'] ?? '',
      aadhaarNumber: json['aadhaarNumber'] ?? '',
      bankAccount: json['bankAccount'] ?? '',
      bankName: json['bankName'] ?? '',
      bankIfsc: json['bankIfsc'] ?? '',
      emergencyContact: json['emergencyContact'] ?? '',
      addressLine1: json['addressLine1'] ?? '',
      addressLine2: json['addressLine2'] ?? '',
      city: json['city'] ?? '',
      latitude: json['latitude'],
      longitude: json['longitude'],
      profilePhotoPath: json['profilePhotoPath'],
      licenseFrontPath: json['licenseFrontPath'],
      licenseBackPath: json['licenseBackPath'],
      aadhaarFrontPath: json['aadhaarFrontPath'],
      aadhaarBackPath: json['aadhaarBackPath'],
      rcPath: json['rcPath'],
      insurancePath: json['insurancePath'],
      pucPath: json['pucPath'],
      selfiePath: json['selfiePath'],
    );
  }
}

class RegistrationNotifier extends StateNotifier<RegistrationState> {
  final RegistrationRepository _repository;
  final StorageService _storageService;

  RegistrationNotifier(this._repository, this._storageService)
      : super(RegistrationState(status: RegistrationStatus.initial)) {
    loadDraft();
  }

  // Set values sequentially
  void updateField({
    String? name,
    String? email,
    String? phone,
    String? password,
    String? vehicleType,
    String? vehicleNumber,
    String? drivingLicense,
    String? aadhaarNumber,
    String? bankAccount,
    String? bankName,
    String? bankIfsc,
    String? emergencyContact,
    String? addressLine1,
    String? addressLine2,
    String? city,
    double? latitude,
    double? longitude,
    String? profilePhotoPath,
    String? licenseFrontPath,
    String? licenseBackPath,
    String? aadhaarFrontPath,
    String? aadhaarBackPath,
    String? rcPath,
    String? insurancePath,
    String? pucPath,
    String? selfiePath,
    int? currentStep,
  }) {
    state = state.copyWith(
      name: name,
      email: email,
      phone: phone,
      password: password,
      vehicleType: vehicleType,
      vehicleNumber: vehicleNumber,
      drivingLicense: drivingLicense,
      aadhaarNumber: aadhaarNumber,
      bankAccount: bankAccount,
      bankName: bankName,
      bankIfsc: bankIfsc,
      emergencyContact: emergencyContact,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      city: city,
      latitude: latitude,
      longitude: longitude,
      profilePhotoPath: profilePhotoPath,
      licenseFrontPath: licenseFrontPath,
      licenseBackPath: licenseBackPath,
      aadhaarFrontPath: aadhaarFrontPath,
      aadhaarBackPath: aadhaarBackPath,
      rcPath: rcPath,
      insurancePath: insurancePath,
      pucPath: pucPath,
      selfiePath: selfiePath,
      currentStep: currentStep,
    );
    saveDraft();
  }

  Future<void> fetchLocation() async {
    state = state.copyWith(status: RegistrationStatus.loading, message: 'Fetching location...');
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(status: RegistrationStatus.draft, message: 'Location services disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = state.copyWith(status: RegistrationStatus.draft, message: 'Location permission denied');
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);

      String address = '';
      String city = '';
      if (placemarks.isNotEmpty) {
        final pm = placemarks.first;
        address = '${pm.name ?? pm.street ?? ""}, ${pm.subLocality ?? pm.locality ?? ""}';
        city = pm.locality ?? pm.subAdministrativeArea ?? '';
      }

      state = state.copyWith(
        status: RegistrationStatus.draft,
        latitude: position.latitude,
        longitude: position.longitude,
        addressLine1: address,
        city: city,
      );
      saveDraft();
    } catch (e) {
      Logger.error('fetchLocation error', error: e);
      state = state.copyWith(status: RegistrationStatus.draft, message: 'Failed to retrieve location');
    }
  }

  Future<void> saveDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('registration_draft', jsonEncode(state.toJson()));
    } catch (e) {
      Logger.error('saveDraft error', error: e);
    }
  }

  Future<void> loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftStr = prefs.getString('registration_draft');
      if (draftStr != null) {
        final json = jsonDecode(draftStr) as Map<String, dynamic>;
        state = RegistrationState.fromJson(json);
      } else {
        state = RegistrationState(status: RegistrationStatus.draft);
      }
    } catch (e) {
      Logger.error('loadDraft error', error: e);
      state = RegistrationState(status: RegistrationStatus.draft);
    }
  }

  Future<void> clearDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('registration_draft');
      state = RegistrationState(status: RegistrationStatus.draft);
    } catch (e) {
      Logger.error('clearDraft error', error: e);
    }
  }

  Future<void> checkApplicationStatus() async {
    try {
      final response = await _repository.getApplicationStatus();
      if (response.data['status'] == true) {
        final kyc = response.data['kyc_status']; // Pending, Approved, Flagged
        final status = response.data['status']; // Pending, Active, Suspended
        final reason = response.data['flag_reason'];

        if (kyc == 'Flagged' || status == 'Rejected') {
          state = state.copyWith(status: RegistrationStatus.rejected, rejectionReason: reason);
        } else if (kyc == 'Pending') {
          state = state.copyWith(status: RegistrationStatus.pendingReview);
        } else if (kyc == 'Approved') {
          state = state.copyWith(status: RegistrationStatus.submitted);
        }
      }
    } catch (_) {}
  }

  Future<bool> submitRegistration() async {
    state = state.copyWith(status: RegistrationStatus.submitting);
    try {
      // 1. Submit basic registration fields
      final regResponse = await _repository.register({
        'name': state.name,
        'email': state.email,
        'phone': state.phone,
        'password': state.password,
        'vehicle_type': state.vehicleType,
        'vehicle_number': state.vehicleNumber.isNotEmpty ? state.vehicleNumber : null,
        'driving_license': state.drivingLicense.isNotEmpty ? state.drivingLicense : null,
        'aadhaar_number': state.aadhaarNumber,
        'bank_account': state.bankAccount,
        'bank_name': state.bankName,
        'bank_ifsc': state.bankIfsc,
        'emergency_contact': state.emergencyContact,
        'address_line_1': state.addressLine1,
        'address_line_2': state.addressLine2.isNotEmpty ? state.addressLine2 : null,
        'city': state.city,
        'latitude': state.latitude,
        'longitude': state.longitude,
      });

      if (regResponse.data['status'] == true) {
        // Save the active token from response for subsequent document uploads
        final token = regResponse.data['data']['token'];
        await _storageService.saveToken(token);

        // 2. Upload profile photo
        if (state.profilePhotoPath != null) {
          await _repository.uploadProfile(File(state.profilePhotoPath!));
        }

        // 3. Upload selfie
        if (state.selfiePath != null) {
          await _repository.uploadSelfie(File(state.selfiePath!));
        }

        // 4. Upload rest of documents
        final documents = {
          'license_front': state.licenseFrontPath,
          'license_back': state.licenseBackPath,
          'aadhaar_front': state.aadhaarFrontPath,
          'aadhaar_back': state.aadhaarBackPath,
          'rc': state.rcPath,
          'insurance': state.insurancePath,
          'puc': state.pucPath,
        };

        for (var entry in documents.entries) {
          if (entry.value != null) {
            await _repository.uploadDocument(entry.key, File(entry.value!));
          }
        }

        state = state.copyWith(status: RegistrationStatus.submitted);
        await clearDraft();
        return true;
      }
      state = state.copyWith(status: RegistrationStatus.draft, message: 'Registration submit failed');
      return false;
    } on DioException catch (e) {
      final message = e.response?.data != null && e.response?.data is Map
          ? e.response?.data['message']
          : 'Submission error';
      state = state.copyWith(status: RegistrationStatus.draft, message: message);
      return false;
    } catch (e) {
      state = state.copyWith(status: RegistrationStatus.draft, message: 'An unexpected error occurred');
      return false;
    }
  }

  Future<bool> resubmitApplication() async {
    state = state.copyWith(status: RegistrationStatus.submitting);
    try {
      // Update form edits
      await _repository.updateApplication({
        'name': state.name,
        'phone': state.phone,
        'vehicle_type': state.vehicleType,
        'vehicle_number': state.vehicleNumber.isNotEmpty ? state.vehicleNumber : null,
        'driving_license': state.drivingLicense.isNotEmpty ? state.drivingLicense : null,
        'aadhaar_number': state.aadhaarNumber,
      });

      // Submit verification trigger
      final response = await _repository.resubmit();
      if (response.data['status'] == true) {
        state = state.copyWith(status: RegistrationStatus.pendingReview);
        return true;
      }
      return false;
    } catch (_) {
      state = state.copyWith(status: RegistrationStatus.rejected, message: 'Resubmission failed');
      return false;
    }
  }
}

final registrationNotifierProvider = StateNotifierProvider<RegistrationNotifier, RegistrationState>((ref) {
  final repository = ref.watch(registrationRepositoryProvider);
  final storage = ref.watch(storageServiceProvider);
  return RegistrationNotifier(repository, storage);
});
