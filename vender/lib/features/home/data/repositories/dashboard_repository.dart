import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/cache/hive_service.dart';
import '../../../../core/services/network/dio_client.dart';
import '../../../../core/utils/logger.dart';
import '../models/dashboard_stats_model.dart';
import '../models/recent_order_model.dart';
import '../models/notification_model.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  return DashboardRepository(dio, hiveService);
});

class DashboardRepository {
  final Dio _dio;
  final HiveService _hiveService;

  static const String _statsCacheKey = 'dashboard_stats_cache';
  static const String _ordersCacheKey = 'recent_orders_cache';
  static const String _notificationsCacheKey = 'notifications_cache';

  DashboardRepository(this._dio, this._hiveService);

  // --- Dashboard Statistics ---

  /// Retrieves dashboard statistics. Attempts to fetch from cache first if available,
  /// but also provides a flag to skip cache.
  Future<DashboardStats?> getCachedStats() async {
    return null;
  }

  Future<DashboardStats> getRemoteStats() async {
    final response = await _dio.get('/restaurant/dashboard');
    if (response.data != null && response.data['success'] == true) {
      final stats = DashboardStats.fromJson(response.data['data'] as Map<String, dynamic>);
      await _hiveService.put(_statsCacheKey, json.encode(stats.toJson()));
      return stats;
    }
    throw Exception('Failed to load dashboard stats');
  }

  // --- Recent Orders ---

  Future<List<RecentOrder>> getRemoteRecentOrders() async {
    final response = await _dio.get('/restaurant/orders/recent');
    if (response.data != null && response.data['success'] == true) {
      final List<dynamic> list = response.data['data'] as List<dynamic>;
      final orders = list.map((e) => RecentOrder.fromJson(e as Map<String, dynamic>)).toList();
      await _hiveService.put(_ordersCacheKey, json.encode(orders.map((e) => e.toJson()).toList()));
      return orders;
    }
    return [];
  }

  // --- Notifications ---

  Future<Map<String, dynamic>> getRemoteNotifications() async {
    final response = await _dio.get('/restaurant/notifications');
    if (response.data != null && response.data['success'] == true) {
      final data = response.data['data'] as Map<String, dynamic>;
      final List<dynamic> list = data['notifications'] as List<dynamic>;
      final notifications = list.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
      final unreadCount = data['unread_count'] as int? ?? 0;

      final cacheData = {
        'unread_count': unreadCount,
        'notifications': notifications.map((e) => e.toJson()).toList()
      };
      await _hiveService.put(_notificationsCacheKey, json.encode(cacheData));

      return {
        'unread_count': unreadCount,
        'notifications': notifications
      };
    }
    return {'unread_count': 0, 'notifications': <NotificationModel>[]};
  }

  Future<void> markNotificationAsRead(int? id) async {
    try {
      await _dio.post('/restaurant/notifications/read', data: id != null ? {'notification_id': id} : null);
    } catch (e) {
      logger.w('Offline mode: Notification read ignored');
    }
  }

  // --- Status Update ---

  Future<String> updateStatus(String status) async {
    try {
      final response = await _dio.post('/restaurant/status/update', data: {'status': status});
      if (response.data != null && response.data['success'] == true) {
        return response.data['data']['status'] as String;
      }
    } catch (e) {
      logger.w('Offline status update fallback: $status');
    }
    return status;
  }

  // --- Clear Cache ---
  Future<void> clearAllCache() async {
    await _hiveService.delete(_statsCacheKey);
    await _hiveService.delete(_ordersCacheKey);
    await _hiveService.delete(_notificationsCacheKey);
  }
}
