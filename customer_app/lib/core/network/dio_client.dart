import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/constants.dart';

class DioClient {
  final Dio _dio;
  final _secureStorage = const FlutterSecureStorage();
  final Map<String, Future<Response>> _activeRequests = {};

  DioClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.apiBaseUrl,
            connectTimeout: const Duration(seconds: 5), // Snappy timeout
            receiveTimeout: const Duration(seconds: 5),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Connection': 'keep-alive', // Keep Connection Alive
              'Accept-Encoding': 'gzip, deflate', // Enable HTTP Compression
            },
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: AppConstants.tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            final refreshToken = await _secureStorage.read(key: 'refresh_token');
            if (refreshToken != null) {
              try {
                final response = await Dio().post(
                  '${AppConstants.apiBaseUrl}/auth/refresh-token',
                  data: {'refresh_token': refreshToken},
                );
                final newToken = response.data['data']['token'] as String;
                final newRefreshToken = response.data['data']['refresh_token'] as String;
                await _secureStorage.write(key: AppConstants.tokenKey, value: newToken);
                await _secureStorage.write(key: 'refresh_token', value: newRefreshToken);

                final options = e.requestOptions;
                options.headers['Authorization'] = 'Bearer $newToken';
                final cloneResponse = await Dio().fetch(options);
                return handler.resolve(cloneResponse);
              } catch (_) {
                await _secureStorage.deleteAll();
              }
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;

  String _buildCacheKey(String method, String path, Map<String, dynamic>? queryParams, dynamic data) {
    return '$method:$path:${queryParams?.toString()}:${data?.toString()}';
  }

  // GET Request with Deduplication and Retries
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final cacheKey = _buildCacheKey('GET', path, queryParameters, null);
    
    // Deduplication
    if (_activeRequests.containsKey(cacheKey)) {
      return _activeRequests[cacheKey]!;
    }

    final future = _retryOnFailure(() async {
      try {
        return await _dio.get(
          path, 
          queryParameters: queryParameters, 
          options: options,
          cancelToken: cancelToken,
        );
      } on DioException catch (e) {
        throw _handleError(e);
      }
    });

    _activeRequests[cacheKey] = future;
    
    try {
      final response = await future;
      return response;
    } finally {
      _activeRequests.remove(cacheKey);
    }
  }

  // POST Request with Retries
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _retryOnFailure(() async {
      try {
        return await _dio.post(
          path, 
          data: data, 
          queryParameters: queryParameters, 
          options: options,
          cancelToken: cancelToken,
        );
      } on DioException catch (e) {
        throw _handleError(e);
      }
    });
  }

  // PUT Request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _retryOnFailure(() async {
      try {
        return await _dio.put(path, data: data, queryParameters: queryParameters, options: options);
      } on DioException catch (e) {
        throw _handleError(e);
      }
    });
  }

  // DELETE Request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _retryOnFailure(() async {
      try {
        return await _dio.delete(path, data: data, queryParameters: queryParameters, options: options);
      } on DioException catch (e) {
        throw _handleError(e);
      }
    });
  }

  // Automatic Retry Helper
  Future<Response> _retryOnFailure(Future<Response> Function() requestFn, {int retries = 2}) async {
    int attempts = 0;
    while (true) {
      try {
        return await requestFn();
      } catch (e) {
        attempts++;
        if (attempts >= retries) {
          rethrow;
        }
        // Exponent backoff retry delay
        await Future.delayed(Duration(milliseconds: 300 * attempts));
      }
    }
  }

  // Exception Mapper
  Exception _handleError(DioException error) {
    String message = 'Something went wrong';
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      message = 'Connection timed out. Please try again.';
    } else if (error.type == DioExceptionType.badResponse) {
      final serverMessage = error.response?.data?['message'] ?? error.response?.data?['error'];
      message = serverMessage ?? 'Received invalid response (${error.response?.statusCode})';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'No internet connection. Please check your network.';
    }
    return Exception(message);
  }
}
