import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/history_repository.dart';

enum NotificationsStatus {
  initial,
  loading,
  loaded,
  error,
}

class NotificationsState {
  final NotificationsStatus status;
  final String? errorMessage;
  final List<dynamic> notifications;
  final int unreadCount;
  final String activeCategory; // 'All', 'Deliveries', 'Earnings', 'Support'
  final dynamic selectedNotification;
  final bool detailsLoading;

  NotificationsState({
    required this.status,
    this.errorMessage,
    this.notifications = const [],
    this.unreadCount = 0,
    this.activeCategory = 'All',
    this.selectedNotification,
    this.detailsLoading = false,
  });

  NotificationsState copyWith({
    NotificationsStatus? status,
    String? errorMessage,
    List<dynamic>? notifications,
    int? unreadCount,
    String? activeCategory,
    dynamic selectedNotification,
    bool? detailsLoading,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      activeCategory: activeCategory ?? this.activeCategory,
      selectedNotification: selectedNotification ?? this.selectedNotification,
      detailsLoading: detailsLoading ?? this.detailsLoading,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  final HistoryRepository _repository;

  NotificationsNotifier(this._repository) : super(NotificationsState(status: NotificationsStatus.initial)) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(status: NotificationsStatus.loading);
    try {
      final response = await _repository.getNotifications(
        category: state.activeCategory == 'All' ? null : state.activeCategory,
      );

      if (response.data['status'] == true) {
        final data = response.data['data'];
        state = state.copyWith(
          status: NotificationsStatus.loaded,
          notifications: data['notifications'] ?? [],
          unreadCount: data['unread_count'] ?? 0,
        );
      }
    } catch (e) {
      state = state.copyWith(status: NotificationsStatus.error, errorMessage: e.toString());
    }
  }

  void updateCategory(String category) {
    state = state.copyWith(activeCategory: category);
    loadNotifications();
  }

  Future<void> markAsRead(int id) async {
    try {
      final response = await _repository.markAsRead(id);
      if (response.data['status'] == true) {
        // Toggle locally
        final updated = state.notifications.map((n) {
          if (n['id'] == id) {
            return {...n, 'is_read': true};
          }
          return n;
        }).toList();

        final unread = updated.where((n) => n['is_read'] == false).length;
        state = state.copyWith(notifications: updated, unreadCount: unread);
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      final response = await _repository.markAllAsRead();
      if (response.data['status'] == true) {
        final updated = state.notifications.map((n) {
          return {...n, 'is_read': true};
        }).toList();
        state = state.copyWith(notifications: updated, unreadCount: 0);
      }
    } catch (_) {}
  }

  Future<void> dismiss(int id) async {
    try {
      final response = await _repository.dismissNotification(id);
      if (response.data['status'] == true) {
        final updated = state.notifications.where((n) => n['id'] != id).toList();
        final unread = updated.where((n) => n['is_read'] == false).length;
        state = state.copyWith(notifications: updated, unreadCount: unread);
      }
    } catch (_) {}
  }

  Future<void> loadNotificationDetail(int id) async {
    state = state.copyWith(detailsLoading: true, selectedNotification: null);
    try {
      final response = await _repository.getNotificationDetail(id);
      if (response.data['status'] == true) {
        state = state.copyWith(
          detailsLoading: false,
          selectedNotification: response.data['data'],
        );
        // Also trigger mark read on backend success
        await markAsRead(id);
      }
    } catch (e) {
      state = state.copyWith(detailsLoading: false);
    }
  }
}

final notificationsNotifierProvider = StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  final repository = ref.watch(historyRepositoryProvider);
  return NotificationsNotifier(repository);
});
