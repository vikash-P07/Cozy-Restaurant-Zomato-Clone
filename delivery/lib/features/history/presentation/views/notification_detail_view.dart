import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/notifications_notifier.dart';

class NotificationDetailView extends ConsumerWidget {
  final String id;

  const NotificationDetailView({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsNotifierProvider);
    final notif = state.selectedNotification;

    if (state.detailsLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (notif == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (notif == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFB7122A),
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Notification Detail', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              const Text('Failed to load notification details', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.read(notificationsNotifierProvider.notifier).loadNotificationDetail(int.tryParse(id) ?? 0),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final cat = notif['category']?.toString() ?? 'Deliveries';
    final type = notif['action_type']?.toString() ?? 'delivery';
    final actionId = notif['action_id']?.toString() ?? '';

    IconData icon = Icons.notifications_active;
    Color iconColor = AppColors.primary;

    if (cat == 'Earnings') {
      icon = Icons.payments_outlined;
      iconColor = const Color(0xFF2E7D32);
    } else if (cat == 'Support') {
      icon = Icons.chat_bubble_outline;
      iconColor = const Color(0xFFEF6C00);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Notification Detail',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon Header
            Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: iconColor.withValues(alpha: 0.1),
                child: Icon(icon, color: iconColor, size: 36),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              notif['title'] ?? 'Notification Alert',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),

            // Time & Category Tags
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    cat.toUpperCase(),
                    style: TextStyle(color: iconColor, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '1 hour ago',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Description / Message Details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Text(
                notif['message'] ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.5),
              ),
            ),
            const SizedBox(height: 32),

            // Action / Deep Link Button
            ElevatedButton(
              onPressed: () {
                // Handle deep link redirections
                if (type == 'earnings') {
                  context.go('/wallet');
                } else if (type == 'delivery' && actionId.isNotEmpty) {
                  context.go('/delivery-history');
                } else {
                  context.go('/dashboard');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                type == 'earnings' ? 'Go to Wallet' : (type == 'delivery' ? 'View Delivery History' : 'Go to Dashboard'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            const SizedBox(height: 12),

            // Delete Action
            TextButton(
              onPressed: () async {
                final intId = int.tryParse(id) ?? 0;
                await ref.read(notificationsNotifierProvider.notifier).dismiss(intId);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text(
                'Dismiss Notification',
                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
