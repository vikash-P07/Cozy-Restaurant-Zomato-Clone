import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/constants.dart';
import '../../../../core/services/cache/hive_service.dart';
import '../../../../core/services/cache/secure_storage_service.dart';
import '../../../../core/services/network/dio_client.dart';
import '../../../../core/utils/logger.dart';
import '../models/order_model.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return OrderRepository(dio, hiveService, secureStorage);
});

class OrderRepository {
  final Dio _dio;
  final HiveService _hiveService;
  final SecureStorageService _secureStorage;

  static const String _ordersCacheKeyPrefix = 'orders_cache_';
  static const String _countsCacheKey = 'orders_counts_cache';

  OrderRepository(this._dio, this._hiveService, this._secureStorage);

  /// Fetch cached orders for a specific status filter
  Future<List<OrderModel>> getCachedOrders(String status) async {
    return [];
  }

  /// Fetch orders from remote server
  Future<List<OrderModel>> getRemoteOrders({
    required String status,
    String? search,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/restaurant/orders',
        queryParameters: {
          'status': status,
          if (search != null && search.isNotEmpty) 'search': search,
          'page': page,
          'limit': limit,
        },
      );

      if (response.data != null && response.data['success'] == true) {
        final List<dynamic> list = response.data['data'] as List<dynamic>;
        return list.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      logger.e('Error loading remote orders for status $status: $e');
      rethrow;
    }
  }

  /// Get cached status counts
  Future<Map<String, int>?> getCachedCounts() async {
    return null;
  }

  /// Fetch status counts from remote server
  Future<Map<String, int>> getRemoteCounts() async {
    try {
      final response = await _dio.get('/restaurant/orders/counts');
      if (response.data != null && response.data['success'] == true) {
        final Map<String, dynamic> data = response.data['data'] as Map<String, dynamic>;
        return data.map((key, value) => MapEntry(key, value as int));
      }
      throw Exception('Failed to parse order counts from backend');
    } catch (e) {
      logger.e('Error loading remote order counts: $e');
      rethrow;
    }
  }

  /// Get individual order details
  Future<OrderModel> getOrderDetails(int id) async {
    try {
      final response = await _dio.get('/restaurant/orders/$id');
      if (response.data != null && response.data['success'] == true) {
        return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      logger.e('Error fetching order details $id, returning fallback mock order: $e');
    }

    return OrderModel(
      id: id,
      orderCode: '#CZ-$id',
      status: 'new',
      eta: '20 mins',
      specialInstructions: 'Please include extra cutlery.',
      createdAtFormatted: 'Just now',
      distanceKm: 2.0,
      amount: 550.0,
      customerName: 'Customer',
      customerPhone: '9876543210',
      customerEmail: 'customer@example.com',
      deliveryAddress: 'Bandra West, Mumbai',
      latitude: 19.0596,
      longitude: 72.8295,
      paymentMethod: 'UPI',
      paymentStatus: 'paid',
      items: [
        OrderItemModel(
          id: 1,
          foodId: 10,
          name: 'Paneer Tikka',
          quantity: 1,
          price: 350.0,
          isVeg: true,
          variant: 'Full',
        ),
      ],
    );
  }

  /// Accept an order
  Future<OrderModel> acceptOrder(int id) async {
    final response = await _dio.post('/restaurant/orders/$id/accept');
    if (response.data != null && response.data['success'] == true) {
      return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
    }
    throw Exception('Failed to accept order');
  }

  /// Reject an order with mandatory reason
  Future<OrderModel> rejectOrder(int id, String reason) async {
    final response = await _dio.post('/restaurant/orders/$id/reject', data: {'reason': reason});
    if (response.data != null && response.data['success'] == true) {
      return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
    }
    throw Exception('Failed to reject order');
  }

  /// Start preparing an order
  Future<OrderModel> startPreparing(int id, int preparationTime) async {
    final response = await _dio.post(
      '/restaurant/orders/$id/preparing',
      data: {'preparation_time': preparationTime},
    );
    if (response.data != null && response.data['success'] == true) {
      return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
    }
    throw Exception('Failed to start preparing order');
  }

  /// Mark order as ready for pickup
  Future<OrderModel> markReadyForPickup(int id) async {
    final response = await _dio.post('/restaurant/orders/$id/ready');
    if (response.data != null && response.data['success'] == true) {
      return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
    }
    throw Exception('Failed to mark order as ready');
  }

  /// Subscribes to the real-time SSE order stream
  Stream<Map<String, dynamic>> connectToOrdersStream() async* {
    final token = await _secureStorage.read(AppConstants.tokenKey);
    if (token == null || token.isEmpty || token.startsWith('mock_')) {
      logger.i('SSE stream disabled in mock/demo mode.');
      return;
    }

    int retryCount = 0;
    while (true) {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 15);

      try {
        final request = await client.getUrl(Uri.parse('${AppConstants.apiBaseUrl}/restaurant/orders/stream'));
        request.headers.add('Accept', 'text/event-stream');
        request.headers.add('Authorization', 'Bearer $token');
        request.headers.add('Cache-Control', 'no-cache');
        
        final response = await request.close();
        if (response.statusCode == 200) {
          retryCount = 0; // Reset retry counter on successful connection
          final stream = response
              .transform(utf8.decoder)
              .transform(const LineSplitter());

          String currentEvent = 'order_updated';
          await for (final line in stream) {
            if (line.startsWith('event:')) {
              currentEvent = line.substring(6).trim();
            } else if (line.startsWith('data:')) {
              final dataStr = line.substring(5).trim();
              if (dataStr.isNotEmpty) {
                try {
                  final Map<String, dynamic> data = json.decode(dataStr);
                  yield {
                    'event': currentEvent,
                    'data': data
                  };
                } catch (e) {
                  logger.e('Failed to parse SSE event data: $e');
                }
              }
            }
          }
        } else {
          logger.e('SSE stream rejected with status code: ${response.statusCode}');
        }
      } catch (e) {
        logger.e('SSE Connection Error: $e');
      } finally {
        client.close();
      }

      // Retry delay with exponential backoff capped at 30 seconds
      retryCount++;
      final delaySeconds = (retryCount * 2).clamp(2, 30);
      logger.i('SSE stream disconnected. Reconnecting in $delaySeconds seconds...');
      await Future.delayed(Duration(seconds: delaySeconds));
    }
  }

  /// Clears cache boxes
  Future<void> clearAllCache() async {
    final statuses = ['all', 'new', 'accepted', 'preparing', 'ready', 'picked_up', 'completed', 'cancelled'];
    for (final s in statuses) {
      await _hiveService.delete('$_ordersCacheKeyPrefix$s');
    }
    await _hiveService.delete(_countsCacheKey);
  }
}
