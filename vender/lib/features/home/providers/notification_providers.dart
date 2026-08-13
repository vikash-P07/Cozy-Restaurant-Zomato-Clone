import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/notification_models.dart';
import '../data/repositories/notification_repository.dart';
import 'dashboard_providers.dart';

class NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool isLoading;
  final String? errorMessage;
  final NotificationFilterModel filter;

  NotificationState({
    required this.notifications,
    required this.unreadCount,
    required this.isLoading,
    this.errorMessage,
    required this.filter,
  });

  factory NotificationState.initial() {
    return NotificationState(
      notifications: [],
      unreadCount: 0,
      isLoading: true,
      filter: NotificationFilterModel(),
    );
  }

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    int? unreadCount,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    NotificationFilterModel? filter,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      filter: filter ?? this.filter,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationRepository _repository;
  final Ref _ref;

  NotificationNotifier(this._repository, this._ref) : super(NotificationState.initial()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _repository.getNotifications(
        category: state.filter.category,
        status: state.filter.status,
        highPriorityOnly: state.filter.highPriorityOnly,
      );
      final unread = await _repository.getUnreadCount();

      state = state.copyWith(
        notifications: list,
        unreadCount: unread,
        isLoading: false,
      );
      // Synchronize dashboard counts
      _ref.read(notificationsProvider.notifier).refresh();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load notifications',
      );
    }
  }

  Future<void> updateFilter(NotificationFilterModel newFilter) async {
    state = state.copyWith(filter: newFilter);
    await loadNotifications();
  }

  Future<void> markAsRead(int id) async {
    try {
      await _repository.markAsRead(id);
      final updatedList = state.notifications.map((n) {
        if (n.id == id) return n.copyWith(isRead: true);
        return n;
      }).toList();
      final unread = updatedList.where((n) => !n.isRead).length;
      state = state.copyWith(notifications: updatedList, unreadCount: unread);
      // Synchronize dashboard counts
      _ref.read(notificationsProvider.notifier).refresh();
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      final updatedList = state.notifications.map((n) => n.copyWith(isRead: true)).toList();
      state = state.copyWith(notifications: updatedList, unreadCount: 0);
      // Synchronize dashboard counts
      _ref.read(notificationsProvider.notifier).refresh();
    } catch (_) {}
  }

  Future<void> deleteNotification(int id) async {
    try {
      await _repository.deleteNotification(id);
      final updatedList = state.notifications.where((n) => n.id != id).toList();
      final unread = updatedList.where((n) => !n.isRead).length;
      state = state.copyWith(notifications: updatedList, unreadCount: unread);
      // Synchronize dashboard counts
      _ref.read(notificationsProvider.notifier).refresh();
    } catch (_) {}
  }
}

final notificationStateProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return NotificationNotifier(repo, ref);
});
