import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class RegistrationRepository {
  final DioClient _dioClient;

  RegistrationRepository(this._dioClient);

  Future<Response> register(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/register',
        data: data,
      );
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository register error', error: e);
      rethrow;
    }
  }

  Future<Response> uploadProfile(File file) async {
    try {
      final formData = FormData.fromMap({
        'profile_photo': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });

      final response = await _dioClient.dio.post(
        '/rider/upload-profile',
        data: formData,
      );
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository uploadProfile error', error: e);
      rethrow;
    }
  }

  Future<Response> uploadDocument(String documentType, File file) async {
    try {
      final formData = FormData.fromMap({
        'document_type': documentType,
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });

      final response = await _dioClient.dio.post(
        '/rider/upload-document',
        data: formData,
      );
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository uploadDocument error', error: e);
      rethrow;
    }
  }

  Future<Response> uploadSelfie(File file) async {
    try {
      final formData = FormData.fromMap({
        'selfie': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });

      final response = await _dioClient.dio.post(
        '/rider/upload-selfie',
        data: formData,
      );
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository uploadSelfie error', error: e);
      rethrow;
    }
  }

  Future<Response> getApplicationStatus() async {
    try {
      final response = await _dioClient.dio.get('/rider/application-status');
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository getApplicationStatus error', error: e);
      rethrow;
    }
  }

  Future<Response> updateApplication(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.dio.put(
        '/rider/update-application',
        data: data,
      );
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository updateApplication error', error: e);
      rethrow;
    }
  }

  Future<Response> resubmit() async {
    try {
      final response = await _dioClient.dio.post('/rider/resubmit');
      return response;
    } on DioException catch (e) {
      Logger.error('RegistrationRepository resubmit error', error: e);
      rethrow;
    }
  }
}

final registrationRepositoryProvider = Provider<RegistrationRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return RegistrationRepository(dioClient);
});
