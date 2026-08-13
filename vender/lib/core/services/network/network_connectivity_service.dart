import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/home/providers/dashboard_providers.dart';
import '../../../features/home/providers/menu_providers.dart';
import '../../../features/home/providers/order_providers.dart';
import '../../../features/home/providers/earnings_providers.dart';
import '../../../features/home/providers/reviews_providers.dart';
import '../../../features/home/providers/profile_providers.dart';
import '../../utils/logger.dart';

class NetworkConnectivityService {
  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  NetworkConnectivityService(this._ref) {
    _initListener();
  }

  void _initListener() {
    _subscription = Connectivity().onConnectivityChanged.listen((results) async {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        logger.i('Network reconnected! Automatically reloading all screen data...');
        try {
          // 1. Restaurant Profile, Bank Details, Gallery, Documents, Settings
          _ref.read(profileStateProvider.notifier).loadProfile();
          
          // 2. Dashboard Stats & Notifications
          _ref.read(dashboardStatsProvider.notifier).refresh();
          _ref.read(recentOrdersProvider.notifier).refresh();
          _ref.read(notificationsProvider.notifier).refresh();
          
          // 3. Menu & Categories
          _ref.read(menuListProvider.notifier).loadMenu();
          
          // 4. Orders, Counts & SSE Stream Reconnect
          _ref.read(ordersListProvider.notifier).refresh();
          _ref.read(orderCountsProvider.notifier).refresh();
          _ref.read(ordersListProvider.notifier).reconnectStream();
          
          // 5. Earnings metrics
          _ref.read(earningsStateProvider.notifier).loadEarningsData();
          
          // 6. Reviews & Analytics
          _ref.read(reviewsStateProvider.notifier).loadInitialReviews();
          
        } catch (e) {
          logger.e('Failed to refresh data on reconnect: $e');
        }
      }
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}

final networkConnectivityServiceProvider = Provider<NetworkConnectivityService>((ref) {
  final service = NetworkConnectivityService(ref);
  ref.onDispose(() => service.dispose());
  return service;
});
