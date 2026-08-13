import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVersion();
    });
  }

  void _checkVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersionCode = int.tryParse(packageInfo.buildNumber) ?? 1;

      final dio = ref.read(dioClientProvider);
      final response = await dio.get(
        '/app-releases/check',
        queryParameters: {
          'app_type': 'customer',
          'version_code': currentVersionCode,
        },
      ).timeout(const Duration(seconds: 3));

      if (response.data != null && response.data['status'] == 'success') {
        final updateStatus = response.data['update_status'];
        final currentVersion = response.data['current_version'];

        if (updateStatus == 'force_update' || updateStatus == 'optional_update') {
          final isForce = updateStatus == 'force_update';
          final downloadUrl = currentVersion['play_store_url'] ?? currentVersion['download_url'] ?? '';
          final versionName = currentVersion['version_name'] ?? 'latest';
          final releaseNotes = currentVersion['release_notes'] ?? 'Performance improvements and bug fixes.';

          if (mounted && downloadUrl.isNotEmpty) {
            _showUpdateDialog(isForce, downloadUrl, versionName, releaseNotes);
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Version check failed: $e');
    }
    
    if (mounted) {
      _checkAuth();
    }
  }

  void _showUpdateDialog(bool isForce, String downloadUrl, String versionName, String releaseNotes) {
    showDialog(
      context: context,
      barrierDismissible: !isForce,
      builder: (context) {
        return PopScope(
          canPop: !isForce,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(
                  isForce ? Icons.system_update : Icons.system_update_alt,
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isForce ? 'Force Update Required' : 'New Update Available',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A new version (v$versionName) is available. Please update to continue using the application.',
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (releaseNotes.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Release Notes:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      releaseNotes,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              if (!isForce)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _checkAuth();
                  },
                  child: const Text('Later', style: TextStyle(color: Colors.grey)),
                ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () async {
                  final uri = Uri.parse(downloadUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                child: const Text('Update Now', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _checkAuth() async {
    try {
      // Set a 3-second timeout for the session check to guarantee the splash screen never hangs
      await ref.read(authProvider.notifier).checkActiveSession().timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('Session check timed out. Proceeding to login.');
        },
      );
    } catch (e) {
      debugPrint('Session check failed: $e');
    }
    
    if (!mounted) return;
    
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  )
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'COZY CUSTOMER',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Deliciousness Delivered Instantly',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
