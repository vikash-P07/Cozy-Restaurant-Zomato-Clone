import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/internet_checker_service.dart';
import '../../../../core/services/app_version_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../../authentication/presentation/state/auth_notifier.dart';

enum StartupStatus {
  checkingConfig,
  initializingServices,
  loadingAssets,
  startingDashboard,
  offline,
  maintenance,
  outdated,
  authorized,
  unauthorized,
}

class StartupState {
  final StartupStatus status;
  final String message;
  final double progress;

  StartupState({
    required this.status,
    required this.message,
    required this.progress,
  });

  StartupState copyWith({
    StartupStatus? status,
    String? message,
    double? progress,
  }) {
    return StartupState(
      status: status ?? this.status,
      message: message ?? this.message,
      progress: progress ?? this.progress,
    );
  }
}

class AppStartupNotifier extends StateNotifier<StartupState> {
  final InternetCheckerService internetChecker;
  final AppVersionService versionService;
  final NotificationService notificationService;
  final StorageService storageService;
  final AuthNotifier authNotifier;
  final Ref ref;

  AppStartupNotifier({
    required this.internetChecker,
    required this.versionService,
    required this.notificationService,
    required this.storageService,
    required this.authNotifier,
    required this.ref,
  })  : super(StartupState(
          status: StartupStatus.checkingConfig,
          message: 'Checking App Configuration...',
          progress: 0.2,
        )) {
    runStartupSequence();
  }

  Future<void> runStartupSequence() async {
    try {
      // Stage 1: Internet Check
      state = state.copyWith(
        status: StartupStatus.checkingConfig,
        message: 'Checking App Configuration...',
        progress: 0.2,
      );
      await Future.delayed(const Duration(milliseconds: 600));

      final hasInternet = await internetChecker.hasInternetConnection();
      if (!hasInternet) {
        state = state.copyWith(status: StartupStatus.offline, progress: 0.2);
        return;
      }

      // Stage 2: App Version check & Maintenance check
      state = state.copyWith(
        status: StartupStatus.initializingServices,
        message: 'Initializing Services...',
        progress: 0.55,
      );
      await Future.delayed(const Duration(milliseconds: 600));

      final versionValid = await versionService.isAppVersionValid();
      if (!versionValid) {
        state = state.copyWith(status: StartupStatus.outdated, progress: 0.55);
        return;
      }

      // Simulated Maintenance Check
      final maintenanceActive = storageService.getBool('simulated_maintenance', defaultValue: false);
      if (maintenanceActive) {
        state = state.copyWith(status: StartupStatus.maintenance, progress: 0.55);
        return;
      }

      // Stage 3: Initializing background services (Notifications, storage, firebase)
      state = state.copyWith(
        status: StartupStatus.loadingAssets,
        message: 'Loading Assets...',
        progress: 0.85,
      );
      await notificationService.initialize();
      await Future.delayed(const Duration(milliseconds: 600));

      // Stage 4: Starting dashboard and session verification
      state = state.copyWith(
        status: StartupStatus.startingDashboard,
        message: 'Starting Partner Dashboard...',
        progress: 1.0,
      );
      await Future.delayed(const Duration(milliseconds: 600));

      // Verify Session JWT Token & Account status
      await authNotifier.checkSession();
      final authStateVal = ref.read(authNotifierProvider);

      if (authStateVal.status == AuthStatus.authenticated) {
        state = state.copyWith(status: StartupStatus.authorized);
      } else {
        state = state.copyWith(status: StartupStatus.unauthorized);
      }
    } catch (e, stackTrace) {
      Logger.error('Error during startup sequence', error: e, stackTrace: stackTrace);
      state = state.copyWith(status: StartupStatus.unauthorized);
    }
  }
}

final appStartupProvider = StateNotifierProvider<AppStartupNotifier, StartupState>((ref) {
  final internetChecker = ref.watch(internetCheckerServiceProvider);
  final versionService = ref.watch(appVersionServiceProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  final authNotifier = ref.watch(authNotifierProvider.notifier);

  return AppStartupNotifier(
    internetChecker: internetChecker,
    versionService: versionService,
    notificationService: notificationService,
    storageService: storageService,
    authNotifier: authNotifier,
    ref: ref,
  );
});
