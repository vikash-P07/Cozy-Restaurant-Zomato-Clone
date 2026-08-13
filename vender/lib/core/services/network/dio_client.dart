import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';
import '../cache/secure_storage_service.dart';
import '../../utils/logger.dart';
import 'network_exceptions.dart';

final dioProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  // Add interceptors
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        logger.d('Dio Request: [${options.method}] ${options.path}');
        // Attach JWT token from secure storage if present
        final token = await secureStorage.read(AppConstants.tokenKey);
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        final deviceToken = await secureStorage.read(AppConstants.deviceTokenKey);
        if (deviceToken != null && deviceToken.isNotEmpty) {
          options.headers['X-Device-Token'] = deviceToken;
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        logger.d('Dio Response: [${response.statusCode}] ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        logger.e('Dio Error: [${e.response?.statusCode}] ${e.requestOptions.path} - ${e.message}');
        final exception = NetworkException.fromDioError(e);
        return handler.next(
          DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: e.type,
            error: exception,
            message: exception.message,
          ),
        );
      },
    ),
  );

  return dio;
});
