import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/global_providers.dart';

class CheckingSessionScreen extends ConsumerStatefulWidget {
  const CheckingSessionScreen({super.key});

  @override
  ConsumerState<CheckingSessionScreen> createState() => _CheckingSessionScreenState();
}

class _CheckingSessionScreenState extends ConsumerState<CheckingSessionScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger initial auth check
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen to changes in auth status
    ref.listen<AuthState>(authProvider, (previous, next) {
      switch (next.status) {
        case AuthStatus.authenticated:
          context.go('/home');
          break;
        case AuthStatus.unauthenticated:
          if (next.restaurantStatus == 'Incomplete') {
            context.go('/register/welcome');
          } else {
            context.go('/welcome');
          }
          break;
        case AuthStatus.pendingApproval:
          context.go('/approval-pending');
          break;
        case AuthStatus.rejected:
          context.go('/account-rejected');
          break;
        case AuthStatus.internetError:
          context.go('/internet-error');
          break;
        default:
          break;
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.surfaceDark : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            Text(
              'Checking session status...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
