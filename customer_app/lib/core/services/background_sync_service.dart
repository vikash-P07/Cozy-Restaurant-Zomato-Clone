import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/authentication/presentation/auth_provider.dart';
import '../../features/wallet/presentation/wallet_provider.dart';
import '../../features/notifications/presentation/notifications_provider.dart';

class BackgroundSyncService {
  final Ref _ref;
  Timer? _timer;

  BackgroundSyncService(this._ref) {
    _ref.listen(authProvider, (previous, next) {
      if (next.isAuthenticated) {
        startSync();
      } else {
        stopSync();
      }
    });

    if (_ref.read(authProvider).isAuthenticated) {
      startSync();
    }
  }

  void startSync() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 60), (timer) {
      _performSync();
    });
  }

  void stopSync() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _performSync() async {
    try {
      if (kDebugMode) {
        print('Background Sync Service: Triggering updates...');
      }
      await Future.wait([
        _ref.read(walletProvider.notifier).loadWalletSummary(),
        _ref.read(notificationProvider.notifier).loadNotifications(),
      ]);
    } catch (_) {
      // Fail silently to prevent crashing active user sessions
    }
  }
}

final backgroundSyncServiceProvider = Provider<BackgroundSyncService>((ref) {
  return BackgroundSyncService(ref);
});
