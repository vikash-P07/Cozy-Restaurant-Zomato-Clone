import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class RequestRepository {
  final DioClient _dioClient;

  RequestRepository(this._dioClient);

  Future<Response> getDeliveryRequests() async {
    try {
      final response = await _dioClient.dio.get('/rider/delivery-requests');
      return response;
    } on DioException catch (e) {
      Logger.error('RequestRepository getDeliveryRequests error', error: e);
      rethrow;
    }
  }

  Future<Response> getDeliveryRequest(String id) async {
    try {
      final response = await _dioClient.dio.get('/rider/delivery-request/$id');
      return response;
    } on DioException catch (e) {
      Logger.error('RequestRepository getDeliveryRequest error', error: e);
      rethrow;
    }
  }

  Future<Response> acceptRequest(String id) async {
    try {
      final response = await _dioClient.dio.post('/rider/delivery-request/$id/accept');
      return response;
    } on DioException catch (e) {
      Logger.error('RequestRepository acceptRequest error', error: e);
      rethrow;
    }
  }

  Future<Response> rejectRequest(String id, String reason) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/delivery-request/$id/reject',
        data: {'reason': reason},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('RequestRepository rejectRequest error', error: e);
      rethrow;
    }
  }

  Future<Response> getNearbyOrders() async {
    try {
      final response = await _dioClient.dio.get('/rider/nearby-orders');
      return response;
    } on DioException catch (e) {
      Logger.error('RequestRepository getNearbyOrders error', error: e);
      rethrow;
    }
  }
}

final requestRepositoryProvider = Provider<RequestRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return RequestRepository(dioClient);
});
