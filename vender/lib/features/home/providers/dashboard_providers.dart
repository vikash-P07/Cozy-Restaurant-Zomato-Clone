import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/dashboard_stats_model.dart';
import '../data/models/recent_order_model.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/dashboard_repository.dart';
import '../../../core/utils/logger.dart';

// --- Dashboard Statistics Provider ---

final dashboardStatsProvider = AutoDisposeAsyncNotifierProvider<DashboardStatsNotifier, DashboardStats>(() {
  return DashboardStatsNotifier();
});

class DashboardStatsNotifier extends AutoDisposeAsyncNotifier<DashboardStats> {
  late final DashboardRepository _repository;
  Timer? _refreshTimer;

  @override
  FutureOr<DashboardStats> build() async {
    _repository = ref.watch(dashboardRepositoryProvider);
    
    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    _startPeriodicRefresh();

    return _repository.getRemoteStats();
  }

  Future<void> _fetchRemoteStatsSilent() async {
    try {
      final remote = await _repository.getRemoteStats();
      state = AsyncValue.data(remote);
    } catch (e) {
      logger.w('Silent statistics background refresh failed: $e');
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final remote = await _repository.getRemoteStats();
      state = AsyncValue.data(remote);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleStatus(bool isOpen) async {
    final originalState = state;
    final newStatusString = isOpen ? 'Open' : 'Closed';
    
    // Optimistic UI update
    if (state.hasValue) {
      final stats = state.value!;
      state = AsyncValue.data(stats.copyWith(status: isOpen ? 'Active' : 'Closed'));
    }

    try {
      final finalStatus = await _repository.updateStatus(newStatusString);
      if (state.hasValue) {
        state = AsyncValue.data(state.value!.copyWith(status: finalStatus));
      }
    } catch (e) {
      logger.e('Failed to toggle restaurant status: $e');
      state = originalState; // Revert optimistic state
      rethrow;
    }
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _fetchRemoteStatsSilent();
    });
  }
}

// --- Recent Orders Provider ---

final recentOrdersProvider = AutoDisposeAsyncNotifierProvider<RecentOrdersNotifier, List<RecentOrder>>(() {
  return RecentOrdersNotifier();
});

class RecentOrdersNotifier extends AutoDisposeAsyncNotifier<List<RecentOrder>> {
  late final DashboardRepository _repository;
  Timer? _refreshTimer;

  @override
  FutureOr<List<RecentOrder>> build() async {
    _repository = ref.watch(dashboardRepositoryProvider);

    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    _startPeriodicRefresh();

    return _repository.getRemoteRecentOrders();
  }

  Future<void> _fetchRemoteRecentOrdersSilent() async {
    try {
      final remote = await _repository.getRemoteRecentOrders();
      state = AsyncValue.data(remote);
    } catch (e) {
      logger.w('Silent recent orders background refresh failed: $e');
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final remote = await _repository.getRemoteRecentOrders();
      state = AsyncValue.data(remote);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _fetchRemoteRecentOrdersSilent();
    });
  }
}

// --- Notifications State Holder ---

class NotificationsState {
  final int unreadCount;
  final List<NotificationModel> notifications;

  NotificationsState({
    required this.unreadCount,
    required this.notifications,
  });

  NotificationsState copyWith({
    int? unreadCount,
    List<NotificationModel>? notifications,
  }) {
    return NotificationsState(
      unreadCount: unreadCount ?? this.unreadCount,
      notifications: notifications ?? this.notifications,
    );
  }
}

// --- Notifications Provider ---

final notificationsProvider = AutoDisposeAsyncNotifierProvider<NotificationsNotifier, NotificationsState>(() {
  return NotificationsNotifier();
});

class NotificationsNotifier extends AutoDisposeAsyncNotifier<NotificationsState> {
  late final DashboardRepository _repository;
  Timer? _refreshTimer;

  @override
  FutureOr<NotificationsState> build() async {
    _repository = ref.watch(dashboardRepositoryProvider);

    ref.onDispose(() {
      _refreshTimer?.cancel();
    });

    _startPeriodicRefresh();

    final remote = await _repository.getRemoteNotifications();
    return NotificationsState(
      unreadCount: remote['unread_count'] as int,
      notifications: remote['notifications'] as List<NotificationModel>,
    );
  }

  Future<void> _fetchRemoteNotificationsSilent() async {
    try {
      final remote = await _repository.getRemoteNotifications();
      state = AsyncValue.data(NotificationsState(
        unreadCount: remote['unread_count'] as int,
        notifications: remote['notifications'] as List<NotificationModel>,
      ));
    } catch (e) {
      logger.w('Silent notifications background refresh failed: $e');
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final remote = await _repository.getRemoteNotifications();
      state = AsyncValue.data(NotificationsState(
        unreadCount: remote['unread_count'] as int,
        notifications: remote['notifications'] as List<NotificationModel>,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _repository.markNotificationAsRead(id);
      
      // Local state update immediately
      if (state.hasValue) {
        final val = state.value!;
        final updatedList = val.notifications.map((n) {
          if (n.id == id) {
            return n.copyWith(isRead: true);
          }
          return n;
        }).toList();

        final newUnread = val.unreadCount > 0 ? val.unreadCount - 1 : 0;
        state = AsyncValue.data(NotificationsState(
          unreadCount: newUnread,
          notifications: updatedList,
        ));
      }
    } catch (e) {
      logger.e('Failed to mark notification $id as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _repository.markNotificationAsRead(null);
      
      // Update state locally
      if (state.hasValue) {
        final val = state.value!;
        final updatedList = val.notifications.map((n) => n.copyWith(isRead: true)).toList();
        state = AsyncValue.data(NotificationsState(
          unreadCount: 0,
          notifications: updatedList,
        ));
      }
    } catch (e) {
      logger.e('Failed to mark all notifications as read: $e');
    }
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _fetchRemoteNotificationsSilent();
    });
  }
}
