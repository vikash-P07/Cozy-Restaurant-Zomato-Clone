import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/network/dio_client.dart';
import '../../../core/utils/logger.dart';

class RegistrationFormState {
  final int step;
  final String name;
  final String cuisineType;
  final String city;
  final String address;
  
  // Owner Info
  final String ownerName;
  final String ownerPhone;
  final String ownerEmail;
  final String ownerPassword;
  
  // Location
  final double latitude;
  final double longitude;
  final double deliveryRadius;
  
  // Bank Details
  final String bankAccountName;
  final String bankAccountNumber;
  final String bankIfsc;
  final String bankUpi;

  // File Paths / URLs on Server
  final String logoUrl;
  final String coverUrl;
  final List<String> galleryUrls;
  final Map<String, String> documentUrls; // document_type -> url

  // Uploading progress: file_key -> percentage
  final Map<String, double> uploadProgress;
  final bool isSubmitting;
  final String? error;

  RegistrationFormState({
    this.step = 0,
    this.name = '',
    this.cuisineType = '',
    this.city = '',
    this.address = '',
    this.ownerName = '',
    this.ownerPhone = '',
    this.ownerEmail = '',
    this.ownerPassword = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.deliveryRadius = 5.0,
    this.bankAccountName = '',
    this.bankAccountNumber = '',
    this.bankIfsc = '',
    this.bankUpi = '',
    this.logoUrl = '',
    this.coverUrl = '',
    this.galleryUrls = const [],
    this.documentUrls = const {},
    this.uploadProgress = const {},
    this.isSubmitting = false,
    this.error,
  });

  RegistrationFormState copyWith({
    int? step,
    String? name,
    String? cuisineType,
    String? city,
    String? address,
    String? ownerName,
    String? ownerPhone,
    String? ownerEmail,
    String? ownerPassword,
    double? latitude,
    double? longitude,
    double? deliveryRadius,
    String? bankAccountName,
    String? bankAccountNumber,
    String? bankIfsc,
    String? bankUpi,
    String? logoUrl,
    String? coverUrl,
    List<String>? galleryUrls,
    Map<String, String>? documentUrls,
    Map<String, double>? uploadProgress,
    bool? isSubmitting,
    String? error,
  }) {
    return RegistrationFormState(
      step: step ?? this.step,
      name: name ?? this.name,
      cuisineType: cuisineType ?? this.cuisineType,
      city: city ?? this.city,
      address: address ?? this.address,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerPassword: ownerPassword ?? this.ownerPassword,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      deliveryRadius: deliveryRadius ?? this.deliveryRadius,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankIfsc: bankIfsc ?? this.bankIfsc,
      bankUpi: bankUpi ?? this.bankUpi,
      logoUrl: logoUrl ?? this.logoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      galleryUrls: galleryUrls ?? this.galleryUrls,
      documentUrls: documentUrls ?? this.documentUrls,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step': step,
      'name': name,
      'cuisineType': cuisineType,
      'city': city,
      'address': address,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'ownerEmail': ownerEmail,
      'ownerPassword': ownerPassword,
      'latitude': latitude,
      'longitude': longitude,
      'deliveryRadius': deliveryRadius,
      'bankAccountName': bankAccountName,
      'bankAccountNumber': bankAccountNumber,
      'bankIfsc': bankIfsc,
      'bankUpi': bankUpi,
      'logoUrl': logoUrl,
      'coverUrl': coverUrl,
      'galleryUrls': galleryUrls,
      'documentUrls': documentUrls,
    };
  }

  factory RegistrationFormState.fromJson(Map<String, dynamic> json) {
    return RegistrationFormState(
      step: json['step'] ?? 0,
      name: json['name'] ?? '',
      cuisineType: json['cuisineType'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerPhone: json['ownerPhone'] ?? '',
      ownerEmail: json['ownerEmail'] ?? '',
      ownerPassword: json['ownerPassword'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      deliveryRadius: (json['deliveryRadius'] as num?)?.toDouble() ?? 5.0,
      bankAccountName: json['bankAccountName'] ?? '',
      bankAccountNumber: json['bankAccountNumber'] ?? '',
      bankIfsc: json['bankIfsc'] ?? '',
      bankUpi: json['bankUpi'] ?? '',
      logoUrl: json['logoUrl'] ?? '',
      coverUrl: json['coverUrl'] ?? '',
      galleryUrls: List<String>.from(json['galleryUrls'] ?? []),
      documentUrls: Map<String, String>.from(json['documentUrls'] ?? {}),
    );
  }
}

class RegistrationNotifier extends StateNotifier<RegistrationFormState> {
  final Ref _ref;
  static const String _draftKey = 'restaurant_registration_draft';

  RegistrationNotifier(this._ref) : super(RegistrationFormState()) {
    loadDraft();
  }

  Dio get _dio => _ref.read(dioProvider);

  Future<void> loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_draftKey);
      if (raw != null) {
        state = RegistrationFormState.fromJson(json.decode(raw));
      }
    } catch (e) {
      logger.e('Failed to load draft: $e');
    }
  }

  Future<void> saveDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_draftKey, json.encode(state.toJson()));
    } catch (e) {
      logger.e('Failed to save draft: $e');
    }
  }

  void updateField({
    int? step,
    String? name,
    String? cuisineType,
    String? city,
    String? address,
    String? ownerName,
    String? ownerPhone,
    String? ownerEmail,
    String? ownerPassword,
    double? latitude,
    double? longitude,
    double? deliveryRadius,
    String? bankAccountName,
    String? bankAccountNumber,
    String? bankIfsc,
    String? bankUpi,
  }) {
    state = state.copyWith(
      step: step,
      name: name,
      cuisineType: cuisineType,
      city: city,
      address: address,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      ownerEmail: ownerEmail,
      ownerPassword: ownerPassword,
      latitude: latitude,
      longitude: longitude,
      deliveryRadius: deliveryRadius,
      bankAccountName: bankAccountName,
      bankAccountNumber: bankAccountNumber,
      bankIfsc: bankIfsc,
      bankUpi: bankUpi,
    );
    saveDraft();
  }

  /// Reset draft cache on successful submission
  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
    state = RegistrationFormState();
  }

  /// Upload Logo File
  Future<bool> uploadLogo(File file) async {
    return _uploadFile(
      endpoint: '/restaurant/upload-logo',
      file: file,
      fieldKey: 'logo',
      onSuccess: (url) {
        state = state.copyWith(logoUrl: url);
      },
    );
  }

  /// Upload Cover Image File
  Future<bool> uploadCover(File file) async {
    return _uploadFile(
      endpoint: '/restaurant/upload-cover',
      file: file,
      fieldKey: 'cover',
      onSuccess: (url) {
        state = state.copyWith(coverUrl: url);
      },
    );
  }

  /// Upload Gallery Image Files
  Future<bool> uploadGallery(List<File> files) async {
    if (files.isEmpty) return true;
    
    state = state.copyWith(
      uploadProgress: {...state.uploadProgress, 'gallery': 0.0},
    );

    try {
      final multipartFiles = <MultipartFile>[];
      for (final f in files) {
        multipartFiles.add(await MultipartFile.fromFile(f.path));
      }

      final formData = FormData.fromMap({
        'images': multipartFiles,
      });

      final response = await _dio.post(
        '/restaurant/upload-gallery',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = sent / total;
          state = state.copyWith(
            uploadProgress: {...state.uploadProgress, 'gallery': progress},
          );
        },
      );

      if (response.data['success'] == true) {
        final urls = List<String>.from(response.data['data']['urls'] ?? []);
        state = state.copyWith(
          galleryUrls: [...state.galleryUrls, ...urls],
        );
        saveDraft();
        return true;
      }
    } catch (e) {
      logger.e('Gallery upload failed: $e');
    }
    return false;
  }

  /// Upload Verification Document File
  Future<bool> uploadDocument(String docType, File file) async {
    return _uploadFile(
      endpoint: '/restaurant/upload-documents',
      file: file,
      fieldKey: docType,
      onSuccess: (url) {
        final updatedDocs = {...state.documentUrls, docType: url};
        state = state.copyWith(documentUrls: updatedDocs);
      },
    );
  }

  Future<bool> _uploadFile({
    required String endpoint,
    required File file,
    required String fieldKey,
    required Function(String url) onSuccess,
  }) async {
    state = state.copyWith(
      uploadProgress: {...state.uploadProgress, fieldKey: 0.0},
    );

    try {
      final formData = FormData.fromMap({
        fieldKey: await MultipartFile.fromFile(file.path),
      });

      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: (sent, total) {
          final progress = sent / total;
          state = state.copyWith(
            uploadProgress: {...state.uploadProgress, fieldKey: progress},
          );
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final url = data[fieldKey] ?? data['url'] ?? '';
        onSuccess(url);
        saveDraft();
        return true;
      }
    } catch (e) {
      logger.e('Upload to $endpoint failed: $e');
    }
    return false;
  }

  /// Submit the registration form draft to Laravel
  Future<bool> submitRegistration() async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      // 1. Initial register call to create the restaurant and owner account with password
      final registerRes = await _dio.post(
        '/restaurant/register',
        data: {
          'name': state.name,
          'owner_name': state.ownerName.isNotEmpty ? state.ownerName : 'Owner of ${state.name}',
          'owner_email': state.ownerEmail.isNotEmpty ? state.ownerEmail : '${state.name.replaceAll(' ', '').toLowerCase()}@COZY.com',
          'owner_phone': state.ownerPhone.isNotEmpty ? state.ownerPhone : state.name.hashCode.toString().padRight(10, '0').substring(0, 10),
          'password': state.ownerPassword.isNotEmpty ? state.ownerPassword : 'default123456',
          'cuisine_type': state.cuisineType,
          'city': state.city,
          'address': state.address,
        },
      );

      if (registerRes.data['success'] != true) {
        state = state.copyWith(isSubmitting: false, error: 'Registration initialization failed.');
        return false;
      }

      final data = registerRes.data['data'];
      final token = data['token'];
      if (token != null) {
        // Automatically set the new token for subsequent requests during onboarding uploads
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }

      // 2. Submit location, bank and finalize registration status as Pending
      final updateRes = await _dio.put(
        '/restaurant/update-registration',
        data: {
          'name': state.name,
          'cuisine_type': state.cuisineType,
          'city': state.city,
          'address': state.address,
          'latitude': state.latitude,
          'longitude': state.longitude,
          'delivery_radius': state.deliveryRadius,
          'bank_account_name': state.bankAccountName,
          'bank_account_number': state.bankAccountNumber,
          'bank_ifsc': state.bankIfsc,
          'bank_upi': state.bankUpi,
          'submit': true
        },
      );

      if (updateRes.data['success'] == true) {
        state = state.copyWith(isSubmitting: false);
        await clearDraft();
        return true;
      }
      state = state.copyWith(isSubmitting: false, error: updateRes.data['message']);
    } catch (e) {
      logger.e('Failed to submit registration: $e');
      state = state.copyWith(
        isSubmitting: false,
        error: 'Failed to submit registration: $e',
      );
    }
    return false;
  }
}

final registrationProvider = StateNotifierProvider<RegistrationNotifier, RegistrationFormState>((ref) {
  return RegistrationNotifier(ref);
});
