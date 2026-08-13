import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/config/env_config.dart';
import 'core/config/router_config.dart';
import 'core/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'core/services/logger_service.dart';
import 'core/services/network_connectivity_service.dart';
import 'core/widgets/error_boundary.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Storage Services first to enable dynamic configuration and environment selection
  final sharedPrefs = await SharedPreferences.getInstance();
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final storageService = StorageService(secureStorage, sharedPrefs);

  // Load active Environment variables (allowing stored preference to override default)
  final savedEnv = sharedPrefs.getString('app_env');
  await EnvConfig.initialize(overrideEnv: savedEnv);

  // Initialize Firebase (Safely wrapped in case config files are pending setup)
  try {
    // If keys are provided, we initialize Firebase dynamically
    if (EnvConfig.firebaseApiKey.isNotEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: EnvConfig.firebaseApiKey,
          appId: EnvConfig.firebaseAppId,
          messagingSenderId: EnvConfig.firebaseMessagingSenderId,
          projectId: EnvConfig.firebaseProjectId,
        ),
      );
      Logger.info('Firebase initialized successfully from environment config.');
    } else {
      await Firebase.initializeApp();
      Logger.info('Firebase initialized with default configuration.');
    }
  } catch (e, stackTrace) {
    Logger.warning(
      'Firebase initialization skipped or failed (config files might be missing): $e',
      error: e,
      stackTrace: stackTrace,
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const ErrorBoundary(
        child: MyApp(),
      ),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(networkConnectivityServiceProvider);

    return MaterialApp.router(
      title: 'COZY Delivery Partner',
      theme: AppTheme.lightTheme,
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
