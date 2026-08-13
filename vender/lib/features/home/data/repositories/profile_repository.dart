import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/constants.dart';
import '../../../../core/services/network/dio_client.dart';
import '../../../../core/utils/logger.dart';
import '../models/profile_models.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ProfileRepository(dio);
});

class ProfileRepository {
  final Dio _dio;

  ProfileRepository(this._dio);

  String _getCacheKey() => 'profile_cache';

  /// Fetch full restaurant profile with status checking
  Future<RestaurantProfileModel?> getProfile() async {
    try {
      final response = await _dio.get('/restaurant/status');
      if (response.data['success'] == true) {
        final profile = RestaurantProfileModel.fromJson(response.data['data']);
        
        // Cache locally
        final box = await Hive.openBox(AppConstants.cacheBoxName);
        await box.put(_getCacheKey(), jsonEncode(response.data['data']));
        
        return profile;
      }
      return null;
    } catch (e) {
      logger.e('Failed to fetch profile: $e');
      rethrow;
    }
  }

  /// Update Profile Details
  Future<RestaurantProfileModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put('/restaurant/profile', data: data);
    return RestaurantProfileModel.fromJson(response.data['data']);
  }

  /// Update Location details
  Future<RestaurantLocationModel> updateLocation(Map<String, dynamic> data) async {
    final response = await _dio.put('/restaurant/location', data: data);
    return RestaurantLocationModel.fromJson(response.data['data']);
  }

  /// Update Bank Details
  Future<void> updateBankDetails(Map<String, dynamic> data) async {
    await _dio.put('/restaurant/update-registration', data: data);
  }

  /// Update Settings Preferences
  Future<RestaurantSettingModel> updateSettings(Map<String, dynamic> data) async {
    final response = await _dio.put('/restaurant/settings', data: data);
    return RestaurantSettingModel.fromJson(response.data['data']);
  }

  /// Change Password
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _dio.put('/restaurant/change-password', data: {
      'current_password': currentPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPassword,
    });
  }

  /// Upload Logo Image
  Future<String> uploadLogo(String localPath) async {
    final formData = FormData.fromMap({
      'logo': await MultipartFile.fromFile(localPath),
    });
    final response = await _dio.post('/restaurant/upload-logo', data: formData);
    return response.data['data']['path'] ?? response.data['data']['url'];
  }

  /// Upload Cover Image
  Future<String> uploadCover(String localPath) async {
    final formData = FormData.fromMap({
      'cover': await MultipartFile.fromFile(localPath),
    });
    final response = await _dio.post('/restaurant/upload-cover', data: formData);
    return response.data['data']['path'] ?? response.data['data']['url'];
  }

  /// Upload Gallery images
  Future<List<String>> uploadGallery(List<String> localPaths) async {
    final List<MultipartFile> files = [];
    for (final path in localPaths) {
      files.add(await MultipartFile.fromFile(path));
    }
    final formData = FormData.fromMap({
      'images[]': files,
    });
    final response = await _dio.post('/restaurant/upload-gallery', data: formData);
    final data = (response.data['data']['paths'] ?? response.data['data']['urls']) as List;
    return data.map((e) => e.toString()).toList();
  }

  /// Upload Legal Documents
  Future<void> uploadDocuments(Map<String, String> documentFiles) async {
    final Map<String, dynamic> payload = {};
    for (final entry in documentFiles.entries) {
      payload[entry.key] = await MultipartFile.fromFile(entry.value);
    }
    final formData = FormData.fromMap(payload);
    await _dio.post('/restaurant/upload-documents', data: formData);
  }

  /// Logout current session device
  Future<void> logout() async {
    await _dio.post('/restaurant/logout');
  }

  /// Logout all device sessions
  Future<void> logoutAll() async {
    await _dio.post('/restaurant/logout-all');
  }
}
