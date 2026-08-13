import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import 'restaurant_dashboard_screen.dart';
import 'orders_queue_screen.dart';
import 'menu_dashboard_screen.dart';
import 'profile_dashboard_screen.dart';
import 'earnings_dashboard_screen.dart';

final currentTabProvider = StateProvider.autoDispose<int>((ref) => 0);

class MainNavigationScreen extends ConsumerWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(currentTabProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> screens = [
      const RestaurantDashboardScreen(),
      const OrdersQueueScreen(),
      const MenuDashboardScreen(),
      const EarningsDashboardScreen(),
      const ProfileDashboardScreen(),
    ];

    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // If not on Home tab, go back to Home tab (index 0)
        ref.read(currentTabProvider.notifier).state = 0;
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: IndexedStack(
          index: selectedIndex,
          children: screens,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.borderDark : const Color(0xFFEEEEEE),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    context: context,
                    ref: ref,
                    index: 0,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    currentIndex: selectedIndex,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    context: context,
                    ref: ref,
                    index: 1,
                    icon: LucideIcons.receipt,
                    activeIcon: LucideIcons.receipt,
                    label: 'Orders',
                    currentIndex: selectedIndex,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    context: context,
                    ref: ref,
                    index: 2,
                    icon: LucideIcons.chef_hat,
                    activeIcon: LucideIcons.chef_hat,
                    label: 'Menu',
                    currentIndex: selectedIndex,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    context: context,
                    ref: ref,
                    index: 3,
                    icon: LucideIcons.indian_rupee,
                    activeIcon: LucideIcons.indian_rupee,
                    label: 'Earnings',
                    currentIndex: selectedIndex,
                    isDark: isDark,
                  ),
                  _buildNavItem(
                    context: context,
                    ref: ref,
                    index: 4,
                    icon: LucideIcons.user,
                    activeIcon: LucideIcons.user,
                    label: 'Profile',
                    currentIndex: selectedIndex,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required WidgetRef ref,
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int currentIndex,
    required bool isDark,
  }) {
    final isSelected = index == currentIndex;
    final primaryColor = isDark ? const Color(0xFFE23744) : const Color(0xFFB7122A);
    final color = isSelected 
        ? primaryColor 
        : (isDark ? AppColors.textSecondaryDark : const Color(0xFF7F7F7F));

    return InkWell(
      onTap: () {
        ref.read(currentTabProvider.notifier).state = index;
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 24,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: color,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder Screens

class OrdersPlaceholderScreen extends StatelessWidget {
  const OrdersPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildPlaceholder(context, 'Orders Module', LucideIcons.receipt);
  }
}

class MenuPlaceholderScreen extends StatelessWidget {
  const MenuPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildPlaceholder(context, 'Menu Module', LucideIcons.chef_hat);
  }
}

class EarningsPlaceholderScreen extends StatelessWidget {
  const EarningsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildPlaceholder(context, 'Earnings Module', LucideIcons.indian_rupee);
  }
}

class ProfilePlaceholderScreen extends StatelessWidget {
  const ProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildPlaceholder(context, 'Profile Module', LucideIcons.user);
  }
}

Widget _buildPlaceholder(BuildContext context, String moduleName, IconData icon) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Scaffold(
    backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: isDark ? AppColors.textMutedDark : Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            '$moduleName coming soon',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We are currently focusing on the Dashboard module.',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
            ),
          ),
        ],
      ),
    ),
  );
}
