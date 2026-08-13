import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/global_providers.dart';
import '../../common/widgets/primary_button.dart';
import '../../common/widgets/secondary_button.dart';

class ApprovalPendingScreen extends ConsumerWidget {
  const ApprovalPendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'COZY Restaurant Partner',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 16),
                        // Hourglass Illustration
                        CachedNetworkImage(
                          imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAcCoiQmhfQbatzDmO2Bj-1mv3bHzLah4Qa68S21Ilz2uCqxk98QwV7QACzUiRQMI0rBfme0cy6ActbsugeovKmjOdv0VcrzWs3vh05xbYvNNuo_6wHMg8Stg8Ce5CU9afk0DbdN1K1icPoArzqn5TZpJLk84-8cpCuwG3qbG-G9kmf_x2UJjuHaMOBBq_M-yXPSG5BHDYiXBuhZ1hbevyHkrY6gUuXfB7AQBCaoX-J0C-CahUNZ1Lg5oJLfgGZ-S4ice_8Bm-Rq8c',
                          height: 240,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const SizedBox(
                            height: 240,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.hourglass_empty_rounded,
                            size: 100,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Title & Description
                        Text(
                          'Account Under Review',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your restaurant registration is under verification. Our team is ensuring everything is perfect for your launch.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Bento Status Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.secondary.withValues(alpha: 0.1),
                                        ),
                                        child: const Icon(
                                          Icons.pending_actions_rounded,
                                          color: AppColors.secondary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'CURRENT STATUS',
                                            style: TextStyle(
                                              fontSize: 10,
                                              letterSpacing: 1.1,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                                            ),
                                          ),
                                          Text(
                                            'Pending Verification',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: AppColors.secondary),
                                    ),
                                    child: const Text(
                                      'Pending',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 16),
                              Divider(color: isDark ? AppColors.borderDark : AppColors.borderLight, height: 1),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 18,
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Estimated review time: 24-48 hours',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Action CTA Buttons & Footer
                    Column(
                      children: [
                        PrimaryButton(
                          text: 'Contact Support',
                          onPressed: () {
                            // Support trigger placeholder
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Support ticket created. We will contact you soon.')),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          text: 'Logout',
                          onPressed: () async {
                            await ref.read(authProvider.notifier).logout();
                          },
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Restaurant ID: ${authState.restaurantName ?? 'COZY-8829-XP'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
