import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class ProfileRepository {
  final DioClient _dioClient;

  ProfileRepository(this._dioClient);

  Future<Response> getProfile() async {
    try {
      final response = await _dioClient.dio.get('/rider/profile');
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository getProfile error', error: e);
      rethrow;
    }
  }

  Future<Response> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.dio.put('/rider/profile', data: data);
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository updateProfile error', error: e);
      rethrow;
    }
  }

  Future<Response> uploadPhoto(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'photo': await MultipartFile.fromFile(filePath, filename: 'profile_photo.jpg'),
      });
      final response = await _dioClient.dio.post('/rider/profile/photo', data: formData);
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository uploadPhoto error', error: e);
      rethrow;
    }
  }

  Future<Response> getDocuments() async {
    try {
      final response = await _dioClient.dio.get('/rider/documents');
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository getDocuments error', error: e);
      rethrow;
    }
  }

  Future<Response> uploadDocument(String docType, String? docNumber, String filePath, String? expiryDate) async {
    try {
      final dataMap = <String, dynamic>{
        'document_type': docType,
        'file': await MultipartFile.fromFile(filePath, filename: '${docType.replaceAll(" ", "_").toLowerCase()}.jpg'),
      };
      if (docNumber != null) {
        dataMap['document_number'] = docNumber;
      }
      if (expiryDate != null) {
        dataMap['expiry_date'] = expiryDate;
      }
      final formData = FormData.fromMap(dataMap);
      final response = await _dioClient.dio.post('/rider/documents/upload', data: formData);
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository uploadDocument error', error: e);
      rethrow;
    }
  }

  Future<Response> updateBankDetails(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.dio.put('/rider/bank-details', data: data);
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository updateBankDetails error', error: e);
      rethrow;
    }
  }

  Future<Response> updateSettings(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.dio.put('/rider/settings', data: data);
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository updateSettings error', error: e);
      rethrow;
    }
  }

  Future<Response> changePassword(String currentPassword, String newPassword, String confirmPassword) async {
    try {
      final response = await _dioClient.dio.post('/rider/change-password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': confirmPassword,
      });
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository changePassword error', error: e);
      rethrow;
    }
  }

  Future<Response> logout() async {
    try {
      final response = await _dioClient.dio.post('/rider/logout');
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository logout error', error: e);
      rethrow;
    }
  }

  Future<Response> logoutAll() async {
    try {
      final response = await _dioClient.dio.post('/rider/logout-all');
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository logoutAll error', error: e);
      rethrow;
    }
  }

  Future<Response> deleteAccount() async {
    try {
      final response = await _dioClient.dio.post('/rider/delete-account');
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository deleteAccount error', error: e);
      rethrow;
    }
  }

  Future<Response> getFaqs() async {
    try {
      final response = await _dioClient.dio.get('/rider/support/faqs');
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository getFaqs error', error: e);
      rethrow;
    }
  }

  Future<Response> createTicket(String subject, String description, String priority) async {
    try {
      final response = await _dioClient.dio.post('/rider/support/ticket', data: {
        'subject': subject,
        'description': description,
        'priority': priority,
      });
      return response;
    } on DioException catch (e) {
      Logger.error('ProfileRepository createTicket error', error: e);
      rethrow;
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ProfileRepository(dioClient);
});
