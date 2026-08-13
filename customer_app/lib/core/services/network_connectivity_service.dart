import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/presentation/home_provider.dart';

class NetworkConnectivityService {
  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  NetworkConnectivityService(this._ref) {
    _initListener();
  }

  void _initListener() {
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        // Automatically reconnect and refresh live feed data
        _ref.read(homeProvider.notifier).refreshHomeData();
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
