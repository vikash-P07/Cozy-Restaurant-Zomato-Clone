import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class HistoryRepository {
  final DioClient _dioClient;

  HistoryRepository(this._dioClient);

  Future<Response> getDeliveryHistory({
    int page = 1,
    String? filter,
    String? startDate,
    String? endDate,
    String? status,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
      };
      if (filter != null) queryParams['filter'] = filter;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (status != null) queryParams['status'] = status;
      if (search != null) queryParams['search'] = search;

      final response = await _dioClient.dio.get('/rider/delivery-history', queryParameters: queryParams);
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository getDeliveryHistory error', error: e);
      rethrow;
    }
  }

  Future<Response> getDeliveryDetails(int id) async {
    try {
      final response = await _dioClient.dio.get('/rider/delivery-history/$id');
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository getDeliveryDetails error', error: e);
      rethrow;
    }
  }

  Future<Response> getNotifications({String? category}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null) queryParams['category'] = category;

      final response = await _dioClient.dio.get('/rider/notifications', queryParameters: queryParams);
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository getNotifications error', error: e);
      rethrow;
    }
  }

  Future<Response> getNotificationDetail(int id) async {
    try {
      final response = await _dioClient.dio.get('/rider/notifications/$id');
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository getNotificationDetail error', error: e);
      rethrow;
    }
  }

  Future<Response> markAsRead(int id) async {
    try {
      final response = await _dioClient.dio.post('/rider/notifications/read', data: {
        'notification_id': id,
      });
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository markAsRead error', error: e);
      rethrow;
    }
  }

  Future<Response> markAllAsRead() async {
    try {
      final response = await _dioClient.dio.post('/rider/notifications/read-all');
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository markAllAsRead error', error: e);
      rethrow;
    }
  }

  Future<Response> dismissNotification(int id) async {
    try {
      final response = await _dioClient.dio.delete('/rider/notifications/$id');
      return response;
    } on DioException catch (e) {
      Logger.error('HistoryRepository dismissNotification error', error: e);
      rethrow;
    }
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return HistoryRepository(dioClient);
});
