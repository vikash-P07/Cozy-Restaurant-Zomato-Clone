import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/notifications_notifier.dart';

class NotificationsView extends ConsumerWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsNotifierProvider);
    final notifier = ref.read(notificationsNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFB7122A),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => notifier.markAllAsRead(),
            child: const Text('Mark All Read', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category tabs
          Container(
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.white)),
            ),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _buildCategoryTab('All', state, notifier),
                _buildCategoryTab('Deliveries', state, notifier),
                _buildCategoryTab('Earnings', state, notifier),
                _buildCategoryTab('Support', state, notifier),
              ],
            ),
          ),

          // Main list content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => notifier.loadNotifications(),
              color: AppColors.primary,
              child: state.status == NotificationsStatus.loading && state.notifications.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : state.notifications.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.notifications.length,
                          itemBuilder: (context, index) {
                            final notif = state.notifications[index];
                            return _buildNotificationCard(context, notif, notifier);
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTab(String category, NotificationsState state, NotificationsNotifier notifier) {
    final isSelected = state.activeCategory == category;
    return GestureDetector(
      onTap: () => notifier.updateCategory(category),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            category,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined, size: 54, color: AppColors.textSecondary),
            SizedBox(height: 12),
            Text('You have no new notifications.', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, dynamic notif, NotificationsNotifier notifier) {
    final bool isUnread = !(notif['is_read'] ?? true);
    final String cat = notif['category']?.toString() ?? 'Deliveries';

    IconData icon = Icons.notifications;
    Color iconColor = AppColors.primary;

    if (cat == 'Earnings') {
      icon = Icons.payments;
      iconColor = const Color(0xFF2E7D32);
    } else if (cat == 'Support') {
      icon = Icons.chat_bubble;
      iconColor = const Color(0xFFEF6C00);
    } else {
      icon = Icons.local_shipping;
      iconColor = AppColors.primary;
    }

    return Dismissible(
      key: Key(notif['id'].toString()),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) => notifier.dismiss(notif['id']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: InkWell(
          onTap: () {
            notifier.loadNotificationDetail(notif['id']);
            context.push('/notifications/${notif['id']}');
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: iconColor.withValues(alpha: 0.1),
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                notif['title'] ?? 'Alert',
                                style: TextStyle(
                                  fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    '1h ago', // Mock duration or formatted time
                                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 10),
                                  ),
                                  if (isUnread) ...[
                                    const SizedBox(width: 6),
                                    const CircleAvatar(radius: 3, backgroundColor: Colors.blue),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notif['message'] ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isUnread && cat == 'Deliveries') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            notifier.markAsRead(notif['id']);
                            // Trigger route details page
                            context.push('/request-details');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('View Request', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => notifier.dismiss(notif['id']),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE5E5E5)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Dismiss', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
