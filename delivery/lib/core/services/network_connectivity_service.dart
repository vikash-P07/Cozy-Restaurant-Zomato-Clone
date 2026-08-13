import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dashboard/presentation/state/dashboard_notifier.dart';

class NetworkConnectivityService {
  final Ref _ref;
  StreamSubscription<ConnectivityResult>? _subscription;

  NetworkConnectivityService(this._ref) {
    _initListener();
  }

  void _initListener() {
    _subscription = Connectivity().onConnectivityChanged.listen((result) {
      final hasConnection = result != ConnectivityResult.none;
      if (hasConnection) {
        // Automatically reconnect and fetch fresh dashboard API data
        try {
          _ref.read(dashboardNotifierProvider.notifier).fetchDashboardData();
        } catch (_) {}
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
