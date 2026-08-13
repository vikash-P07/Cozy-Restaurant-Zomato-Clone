import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env_config.dart';
import '../services/storage_service.dart';
import '../services/logger_service.dart';

class DioClient {
  final Dio _dio;
  final StorageService _storageService;

  DioClient(this._storageService)
      : _dio = Dio(
          BaseOptions(
            baseUrl: EnvConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _initializeInterceptors();
  }

  Dio get dio => _dio;

  void _initializeInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          Logger.debug('HTTP Request: [${options.method}] ${options.path}');
          
          // Inject JWT from Secure Storage
          final token = await _storageService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          
          return handler.next(options);
        },
        onResponse: (response, handler) {
          Logger.debug('HTTP Response: [${response.statusCode}] ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          Logger.error(
            'HTTP Error: [${error.response?.statusCode}] ${error.requestOptions.path}',
            error: error,
            stackTrace: error.stackTrace,
          );
          
          // Custom status code handling (e.g. logout on 401 Unauthorized)
          if (error.response?.statusCode == 401) {
            Logger.warning('JWT Unauthorized - token might be expired');
            // Log out user or trigger silent token refresh
          }
          
          return handler.next(error);
        },
      ),
    );
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return DioClient(storageService);
});
