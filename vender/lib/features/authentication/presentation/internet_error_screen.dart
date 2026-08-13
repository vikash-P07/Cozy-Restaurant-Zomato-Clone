import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:app_settings/app_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/global_providers.dart';
import '../../common/widgets/primary_button.dart';
import '../../common/widgets/secondary_button.dart';

class InternetErrorScreen extends ConsumerStatefulWidget {
  const InternetErrorScreen({super.key});

  @override
  ConsumerState<InternetErrorScreen> createState() => _InternetErrorScreenState();
}

class _InternetErrorScreenState extends ConsumerState<InternetErrorScreen> {
  bool _isChecking = false;

  void _retry() async {
    setState(() {
      _isChecking = true;
    });

    // Run verification/check
    await ref.read(authProvider.notifier).checkAuthStatus();

    if (mounted) {
      setState(() {
        _isChecking = false;
      });
      
      // If we are still in internetError state, display a failure snackbar
      final state = ref.read(authProvider);
      if (state.status == AuthStatus.internetError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Connection failed. Please check your WiFi or mobile data.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 8),
                      // Broken Router Illustration Container
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              blurRadius: 24,
                            )
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CachedNetworkImage(
                              imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAQI418sN4IyIP8FfAc_FtFG-EZsnbDV47Ks2FrWGJs3nswqoxL0w6taXhEK4pAnE9dTG0J3k4lzSrmQIsZkzZE8un7BD7zx_qHpZv5SNatpeFXZIP2odoGJkz4-N9Wf4ENMyjgp9GzJ0Ux8np2uaqdoYeHJ6wqbaBM5g7mShFdOrfyoUVcLgvKxcQB2tQ3I3KwThVPjKQp3_UCRFiRnzV1hPNL3z6KqcicdzhYfMncw5o6WQ8PYWg_6_JiITmrl_qSDjvVw-oGmRI',
                              width: 140,
                              height: 140,
                              fit: BoxFit.contain,
                              errorWidget: (context, url, error) => const Icon(
                                Icons.wifi_off_rounded,
                                size: 60,
                                color: AppColors.error,
                              ),
                            ),
                            // Floating badges
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.wifi_off_rounded, color: AppColors.error, size: 20),
                              ),
                            ),
                            Positioned(
                              bottom: 20,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Icon(Icons.cloud_off_rounded, color: AppColors.secondary, size: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Copy Content
                      Column(
                        children: [
                          Text(
                            'No Internet Connection',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Please check your connection and try again. Your dashboard will sync once you\'re back online.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Action Buttons
                      Column(
                        children: [
                          PrimaryButton(
                            text: 'Retry',
                            isLoading: _isChecking,
                            onPressed: _retry,
                          ),
                          const SizedBox(height: 12),
                          SecondaryButton(
                            text: 'Check Network Settings',
                            onPressed: () {
                              AppSettings.openAppSettings(type: AppSettingsType.wifi);
                            },
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.support_agent_rounded,
                                size: 20,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Need help? Contact support',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
