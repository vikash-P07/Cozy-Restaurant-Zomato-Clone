import 'package:dio/dio.dart';

class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException({required this.message, this.statusCode});

  @override
  String toString() => message;

  factory NetworkException.fromDioError(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.cancel:
        return NetworkException(message: 'Request to API server was cancelled');
      case DioExceptionType.connectionTimeout:
        return NetworkException(message: 'Connection timeout with API server');
      case DioExceptionType.receiveTimeout:
        return NetworkException(message: 'Receive timeout in connection with API server');
      case DioExceptionType.sendTimeout:
        return NetworkException(message: 'Send timeout in connection with API server');
      case DioExceptionType.badResponse:
        final response = dioException.response;
        final statusCode = response?.statusCode;
        String errorMessage = 'Received invalid response ($statusCode)';
        if (response?.data != null && response?.data is Map) {
          final data = response!.data as Map;
          errorMessage = data['message'] ?? data['error'] ?? errorMessage;
        }
        return NetworkException(message: errorMessage, statusCode: statusCode);
      case DioExceptionType.connectionError:
        return NetworkException(message: 'No internet connection');
      case DioExceptionType.badCertificate:
        return NetworkException(message: 'Bad certificate verification');
      case DioExceptionType.unknown:
      default:
        return NetworkException(message: dioException.message ?? 'Unexpected error occurred');
    }
  }
}
