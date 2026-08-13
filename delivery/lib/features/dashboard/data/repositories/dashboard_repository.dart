import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class DashboardRepository {
  final DioClient _dioClient;

  DashboardRepository(this._dioClient);

  Future<Response> getDashboardData() async {
    try {
      final response = await _dioClient.dio.get('/rider/dashboard');
      return response;
    } on DioException catch (e) {
      Logger.error('DashboardRepository getDashboardData error', error: e);
      rethrow;
    }
  }

  Future<Response> updateRiderStatus(bool isOnline) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/status',
        data: {'status': isOnline ? 'online' : 'offline'},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('DashboardRepository updateRiderStatus error', error: e);
      rethrow;
    }
  }

  Future<Response> getCurrentDelivery() async {
    try {
      final response = await _dioClient.dio.get('/rider/current-delivery');
      return response;
    } on DioException catch (e) {
      Logger.error('DashboardRepository getCurrentDelivery error', error: e);
      rethrow;
    }
  }

  Future<Response> getAvailableOrders() async {
    try {
      final response = await _dioClient.dio.get('/rider/available-orders');
      return response;
    } on DioException catch (e) {
      Logger.error('DashboardRepository getAvailableOrders error', error: e);
      rethrow;
    }
  }

  Future<Response> getPerformance() async {
    try {
      final response = await _dioClient.dio.get('/rider/performance');
      return response;
    } on DioException catch (e) {
      Logger.error('DashboardRepository getPerformance error', error: e);
      rethrow;
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DashboardRepository(dioClient);
});
