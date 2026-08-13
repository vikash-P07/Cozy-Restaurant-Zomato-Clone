import '../../../core/network/dio_client.dart';
import 'notification_models.dart';

class NotificationRepository {
  final DioClient _dioClient;

  NotificationRepository(this._dioClient);

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _dioClient.get('/customer/notifications');
    final list = response.data['data'] as List<dynamic>;
    return list.map((e) => NotificationModel.fromJson(e)).toList();
  }

  Future<void> markAsRead(int id) async {
    try {
      await _dioClient.put('/customer/notifications/$id/read');
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _dioClient.put('/customer/notifications/read-all');
    } catch (_) {}
  }

  Future<void> deleteNotification(int id) async {
    try {
      await _dioClient.delete('/customer/notifications/$id');
    } catch (_) {}
  }

  Future<void> clearAll() async {
    try {
      await _dioClient.delete('/customer/notifications');
    } catch (_) {}
  }
}
