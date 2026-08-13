import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/router.dart';
import 'core/theme/app_theme.dart';
import 'core/cache/hive_cache_manager.dart';
import 'core/services/background_sync_service.dart';
import 'core/services/network_connectivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await HiveCacheManager.initialize();
    await HiveCacheManager.clearAll();
  } catch (e) {
    debugPrint('HiveCacheManager initialization exception: $e');
  }
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start periodic background sync and network connectivity monitor
    ref.read(backgroundSyncServiceProvider);
    ref.read(networkConnectivityServiceProvider);

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'COZY CUSTOMER',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
