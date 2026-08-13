import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/network/dio_client.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVersion();
    });
  }

  void _checkVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersionCode = int.tryParse(packageInfo.buildNumber) ?? 1;

      final dio = ref.read(dioProvider);
      final response = await dio.get(
        '/app-releases/check',
        queryParameters: {
          'app_type': 'restaurant',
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
    
    _navigateToNext();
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
                  color: AppColors.primary,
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
                    _navigateToNext();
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

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      context.go('/checking-session');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Container matching the branding specs
              Container(
                width: size.width * 0.4,
                height: size.width * 0.4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'COZY Restaurant Partner',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Partnering for Operational Excellence',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
