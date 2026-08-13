import '../../../core/config/constants.dart';
import '../../../core/network/dio_client.dart';
import 'order_model.dart';

class OrderRepository {
  final DioClient _dioClient;

  OrderRepository(this._dioClient);

  Future<List<OrderModel>> getMyOrders(int userId) async {
    final response = await _dioClient.get(
      AppConstants.ordersEndpoint,
      queryParameters: {'user_id': userId},
    );
    final list = response.data['orders'] as List<dynamic>? ?? [];
    return list
        .map((j) => OrderModel.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
  }

  Future<List<OrderModel>> getActiveOrders(int userId) async {
    final response = await _dioClient.get(
      AppConstants.activeOrdersEndpoint,
      queryParameters: {'user_id': userId},
    );
    final list = response.data['orders'] as List<dynamic>? ?? [];
    return list
        .map((j) => OrderModel.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
  }

  Future<List<OrderModel>> getCompletedOrders(int userId) async {
    final response = await _dioClient.get(
      AppConstants.completedOrdersEndpoint,
      queryParameters: {'user_id': userId},
    );
    final list = response.data['orders'] as List<dynamic>? ?? [];
    return list
        .map((j) => OrderModel.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
  }

  Future<List<OrderModel>> getCancelledOrders(int userId) async {
    final response = await _dioClient.get(
      AppConstants.cancelledOrdersEndpoint,
      queryParameters: {'user_id': userId},
    );
    final list = response.data['orders'] as List<dynamic>? ?? [];
    return list
        .map((j) => OrderModel.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
  }

  Future<OrderModel> getOrderDetail(int orderId, int userId) async {
    final response = await _dioClient.get(
      '${AppConstants.ordersEndpoint}/$orderId',
      queryParameters: {'user_id': userId},
    );
    return OrderModel.fromJson(
        Map<String, dynamic>.from(response.data['order'] as Map));
  }

  Future<bool> cancelOrder(int orderId, int userId, {String? reason}) async {
    await _dioClient.post(
      '${AppConstants.ordersEndpoint}/$orderId/cancel',
      data: {'user_id': userId, 'reason': reason ?? 'Cancelled by customer'},
    );
    return true;
  }
}

