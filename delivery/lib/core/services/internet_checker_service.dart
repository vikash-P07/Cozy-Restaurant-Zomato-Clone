import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InternetCheckerService {
  final Connectivity _connectivity;

  InternetCheckerService(this._connectivity);

  Future<bool> hasInternetConnection() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Stream<ConnectivityResult> get onConnectivityChanged => _connectivity.onConnectivityChanged;
}

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final internetCheckerServiceProvider = Provider<InternetCheckerService>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return InternetCheckerService(connectivity);
});
