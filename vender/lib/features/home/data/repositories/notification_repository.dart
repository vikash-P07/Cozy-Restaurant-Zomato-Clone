import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/cache/hive_service.dart';
import '../../../../core/services/network/dio_client.dart';
import '../models/notification_models.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  return NotificationRepository(dio, hiveService);
});

class NotificationRepository {
  final Dio _dio;
  final HiveService _hiveService;

  static const String _notificationsCacheKey = 'notifications_cache';

  NotificationRepository(this._dio, this._hiveService);

  /// Fetch Notifications list
  Future<List<NotificationModel>> getNotifications({
    String? category,
    String? status,
    bool highPriorityOnly = false,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null && category != 'All') queryParams['type'] = category;
      if (status != null && status != 'All') queryParams['status'] = status.toLowerCase();
      if (highPriorityOnly) queryParams['priority'] = 'high';

      final response = await _dio.get('/restaurant/notifications', queryParameters: queryParams);
      if (response.data['success'] == true) {
        final List list = response.data['data']['notifications'] ?? [];
        final notifications = list.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
        
        // Cache under unified key
        final unreadCount = response.data['data']['unread_count'] ?? 0;
        final cacheData = {
          'unread_count': unreadCount,
          'notifications': notifications.map((e) => e.toJson()).toList()
        };
        await _hiveService.put(_notificationsCacheKey, jsonEncode(cacheData));

        return notifications;
      }
    } catch (e) {
      // Fallback to cache if request fails
      try {
        final cached = _hiveService.get(_notificationsCacheKey);
        if (cached != null) {
          final decoded = jsonDecode(cached);
          final List list = decoded['notifications'] ?? [];
          return list.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
        }
      } catch (_) {}
    }
    return [];
  }

  /// Get Unread Count
  Future<int> getUnreadCount() async {
    try {
      final response = await _dio.get('/restaurant/notifications/unread-count');
      if (response.data['success'] == true) {
        final unreadCount = response.data['data']['unread_count'] ?? 0;
        
        // Update unread count in cache while keeping existing notifications
        final cached = _hiveService.get(_notificationsCacheKey);
        Map<String, dynamic> decoded = {};
        if (cached != null) {
          decoded = jsonDecode(cached);
        }
        decoded['unread_count'] = unreadCount;
        await _hiveService.put(_notificationsCacheKey, jsonEncode(decoded));

        return unreadCount;
      }
    } catch (_) {
      try {
        final cached = _hiveService.get(_notificationsCacheKey);
        if (cached != null) {
          final decoded = jsonDecode(cached);
          return decoded['unread_count'] ?? 0;
        }
      } catch (_) {}
    }
    return 0;
  }

  /// Get Notification Detail & Mark Read
  Future<NotificationModel?> getNotificationDetail(int id) async {
    final response = await _dio.get('/restaurant/notifications/$id');
    if (response.data['success'] == true) {
      return NotificationModel.fromJson(response.data['data']);
    }
    return null;
  }

  /// Mark Notification Read
  Future<void> markAsRead(int id) async {
    await _dio.put('/restaurant/notifications/$id/read');
  }

  /// Mark All Notifications Read
  Future<void> markAllAsRead() async {
    await _dio.put('/restaurant/notifications/read-all');
  }

  /// Delete Notification
  Future<void> deleteNotification(int id) async {
    await _dio.delete('/restaurant/notifications/$id');
  }
}
