import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/auth_provider.dart';
import '../data/notification_models.dart';
import '../data/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return NotificationRepository(dioClient);
});

class NotificationState {
  final List<NotificationModel> notifications;
  final NotificationSettingsModel settings;
  final bool isLoading;
  final String searchQuery;
  final String selectedTab;

  NotificationState({
    this.notifications = const [],
    this.settings = const NotificationSettingsModel(),
    this.isLoading = false,
    this.searchQuery = '',
    this.selectedTab = 'All',
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    NotificationSettingsModel? settings,
    bool? isLoading,
    String? searchQuery,
    String? selectedTab,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationRepository _repository;

  NotificationNotifier(this._repository) : super(NotificationState()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true);
    try {
      final list = await _repository.getNotifications();
      state = state.copyWith(notifications: list, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void selectTab(String tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void updateSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void markRead(int id) async {
    final nextList = state.notifications.map((n) {
      if (n.id == id) {
        n.isRead = true;
      }
      return n;
    }).toList();
    state = state.copyWith(notifications: nextList);
    await _repository.markAsRead(id);
  }

  void markAllRead() async {
    final nextList = state.notifications.map((n) {
      n.isRead = true;
      return n;
    }).toList();
    state = state.copyWith(notifications: nextList);
    await _repository.markAllAsRead();
  }

  void deleteNotification(int id) async {
    final nextList = List<NotificationModel>.from(state.notifications)..removeWhere((n) => n.id == id);
    state = state.copyWith(notifications: nextList);
    await _repository.deleteNotification(id);
  }

  void clearAll() async {
    state = state.copyWith(notifications: []);
    await _repository.clearAll();
  }

  void toggleSetting(String type) {
    final s = state.settings;
    NotificationSettingsModel nextSettings;
    switch (type) {
      case 'orders':
        nextSettings = s.copyWith(orderNotifications: !s.orderNotifications);
        break;
      case 'offers':
        nextSettings = s.copyWith(offerNotifications: !s.offerNotifications);
        break;
      case 'payments':
        nextSettings = s.copyWith(paymentNotifications: !s.paymentNotifications);
        break;
      case 'wallet':
        nextSettings = s.copyWith(walletNotifications: !s.walletNotifications);
        break;
      default:
        return;
    }
    state = state.copyWith(settings: nextSettings);
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final repo = ref.read(notificationRepositoryProvider);
  return NotificationNotifier(repo);
});
