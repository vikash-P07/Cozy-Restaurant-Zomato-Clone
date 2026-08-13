import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/constants.dart';
import 'core/config/router.dart';
import 'core/theme/app_theme.dart';
import 'core/services/cache/hive_service.dart';
import 'core/services/cache/shared_prefs_service.dart';
import 'core/services/firebase/firebase_service.dart';
import 'core/services/network/network_connectivity_service.dart';
import 'core/utils/logger.dart';

void main() async {
  // Ensure Flutter engine binding is fully initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Databases & Storages
  logger.i('Starting local database initialization...');
  await HiveService.initialize();
  final sharedPreferences = await SharedPreferences.getInstance();

  // Initialize Environment setup
  final savedEnv = sharedPreferences.getString(AppConstants.envKey) ??
      const String.fromEnvironment('APP_ENV', defaultValue: 'local');
  AppConstants.setEnvironment(savedEnv);

  // Initialize Firebase (wrapped in try-catch for Phase 1)
  logger.i('Starting Firebase services initialization...');
  await FirebaseService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(networkConnectivityServiceProvider);
    // Watch Theme state provider
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'COZY Restaurant Partner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
