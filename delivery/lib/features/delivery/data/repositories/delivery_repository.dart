import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/logger_service.dart';

class DeliveryRepository {
  final DioClient _dioClient;

  DeliveryRepository(this._dioClient);

  Future<Response> getActiveDelivery() async {
    try {
      final response = await _dioClient.dio.get('/rider/active-delivery');
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository getActiveDelivery error', error: e);
      rethrow;
    }
  }

  Future<Response> startNavigation(String orderId) async {
    try {
      final response = await _dioClient.dio.post('/rider/start-navigation', data: {'order_id': orderId});
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository startNavigation error', error: e);
      rethrow;
    }
  }

  Future<Response> updateLocation({
    required String orderId,
    required double lat,
    required double lng,
    double? heading,
    double? speed,
    double? accuracy,
    String? timestamp,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/update-location',
        data: {
          'order_id': orderId,
          'latitude': lat,
          'longitude': lng,
          'heading': ?heading,
          'speed': ?speed,
          'accuracy': ?accuracy,
          'timestamp': ?timestamp,
        },
      );
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository updateLocation error', error: e);
      rethrow;
    }
  }

  Future<Response> arrivedRestaurant(String orderId) async {
    try {
      final response = await _dioClient.dio.post('/rider/arrived-restaurant', data: {'order_id': orderId});
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository arrivedRestaurant error', error: e);
      rethrow;
    }
  }

  Future<Response> verifyPickupOtp(String orderId, String otp) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/verify-pickup-otp',
        data: {'order_id': orderId, 'otp': otp},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository verifyPickupOtp error', error: e);
      rethrow;
    }
  }

  Future<Response> startDelivery(String orderId) async {
    try {
      final response = await _dioClient.dio.post('/rider/start-delivery', data: {'order_id': orderId});
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository startDelivery error', error: e);
      rethrow;
    }
  }

  Future<Response> arrivedCustomer(String orderId) async {
    try {
      final response = await _dioClient.dio.post('/rider/arrived-customer', data: {'order_id': orderId});
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository arrivedCustomer error', error: e);
      rethrow;
    }
  }

  Future<Response> verifyDeliveryOtp(String orderId, String otp) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/verify-delivery-otp',
        data: {'order_id': orderId, 'otp': otp},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository verifyDeliveryOtp error', error: e);
      rethrow;
    }
  }

  Future<Response> completeDelivery(String orderId) async {
    try {
      final response = await _dioClient.dio.post('/rider/complete-delivery', data: {'order_id': orderId});
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository completeDelivery error', error: e);
      rethrow;
    }
  }

  Future<Response> failedDelivery(String orderId, String reason) async {
    try {
      final response = await _dioClient.dio.post(
        '/rider/failed-delivery',
        data: {'order_id': orderId, 'reason': reason},
      );
      return response;
    } on DioException catch (e) {
      Logger.error('DeliveryRepository failedDelivery error', error: e);
      rethrow;
    }
  }
}

final deliveryRepositoryProvider = Provider<DeliveryRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DeliveryRepository(dioClient);
});
