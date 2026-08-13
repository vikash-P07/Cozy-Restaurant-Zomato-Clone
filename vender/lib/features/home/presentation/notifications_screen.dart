import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../data/models/notification_models.dart';
import '../providers/notification_providers.dart';
import 'notification_filters_sheet.dart';
import 'notification_details_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationState = ref.watch(notificationStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notifications = notificationState.notifications;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
            if (notificationState.unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFB7122A),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${notificationState.unreadCount}',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Color(0xFFB7122A)),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                builder: (context) => const NotificationFiltersSheet(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.done_all, color: Color(0xFFB7122A)),
            tooltip: 'Mark All Read',
            onPressed: () {
              ref.read(notificationStateProvider.notifier).markAllAsRead();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All notifications marked as read')));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 4-Stitch Screens Navigation Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildNavChip(
                    context,
                    icon: Icons.notifications,
                    label: 'Notifications List',
                    isActive: true,
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                  _buildNavChip(
                    context,
                    icon: Icons.tune,
                    label: 'Filters Sheet',
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                        builder: (context) => const NotificationFiltersSheet(),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildNavChip(
                    context,
                    icon: Icons.description,
                    label: 'Notification Details',
                    onTap: () {
                      final sample = notifications.isNotEmpty
                          ? notifications.first
                          : NotificationModel(
                              id: 999,
                              type: 'new_order',
                              priority: 'high',
                              actionType: 'order',
                              actionId: 'ORD-99210',
                              title: 'Urgent: Order Pending',
                              message: 'Order #88291 from Spicy Bistro requires immediate partner confirmation. The customer has been waiting for 5 minutes.',
                              isRead: false,
                              createdAt: '2 mins ago',
                            );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => NotificationDetailsScreen(notification: sample)),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Main Notifications Content
          Expanded(
            child: notificationState.isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFB7122A)))
                : notificationState.errorMessage != null
                    ? _buildErrorView(ref)
                    : notifications.isEmpty
                        ? _buildEmptyView(context)
                        : RefreshIndicator(
                            color: const Color(0xFFB7122A),
                            onRefresh: () => ref.read(notificationStateProvider.notifier).loadNotifications(),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: notifications.length,
                              itemBuilder: (context, index) {
                                final n = notifications[index];
                                return Dismissible(
                                  key: Key('notif_${n.id}'),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD32F2F),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(Icons.delete, color: Colors.white),
                                  ),
                                  onDismissed: (_) {
                                    ref.read(notificationStateProvider.notifier).deleteNotification(n.id);
                                  },
                                  child: GestureDetector(
                                    onTap: () {
                                      ref.read(notificationStateProvider.notifier).markAsRead(n.id);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => NotificationDetailsScreen(notification: n)),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: n.isRead ? Colors.white.withValues(alpha: 0.8) : Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: n.isRead ? const Color(0xFFE5E5E5) : const Color(0xFFB7122A).withValues(alpha: 0.3),
                                          width: n.isRead ? 1 : 1.5,
                                        ),
                                        boxShadow: n.isRead ? [] : [BoxShadow(color: const Color(0xFFB7122A).withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              color: _getBgColorForType(n.type),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(_getIconForType(n.type), color: _getIconColorForType(n.type), size: 20),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        n.title,
                                                        style: TextStyle(
                                                          fontWeight: n.isRead ? FontWeight.w600 : FontWeight.bold,
                                                          fontSize: 14,
                                                          color: const Color(0xFF271717),
                                                        ),
                                                      ),
                                                    ),
                                                    Text(n.createdAt, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  n.message,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: n.isRead ? const Color(0xFF6E6E6E) : const Color(0xFF271717),
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    if (n.priority == 'high')
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                        margin: const EdgeInsets.only(right: 6),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFFFFDAD6),
                                                          borderRadius: BorderRadius.circular(999),
                                                        ),
                                                        child: const Text('High Priority', style: TextStyle(color: Color(0xFFD32F2F), fontSize: 10, fontWeight: FontWeight.bold)),
                                                      ),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: n.isRead ? const Color(0xFFF8F8F8) : const Color(0xFFFFE9E8),
                                                        borderRadius: BorderRadius.circular(999),
                                                      ),
                                                      child: Text(
                                                        n.isRead ? 'Read' : 'Unread',
                                                        style: TextStyle(
                                                          color: n.isRead ? const Color(0xFF6E6E6E) : const Color(0xFFB7122A),
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFB7122A) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: isActive ? const Color(0xFFB7122A) : const Color(0xFFE5E5E5)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isActive ? Colors.white : const Color(0xFFB7122A)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFF271717),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0EF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_none_rounded, size: 60, color: Color(0xFFB7122A)),
          ),
          const SizedBox(height: 16),
          const Text('No Notifications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
          const SizedBox(height: 8),
          const Text("We'll notify you when something important happens", style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildErrorView(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Color(0xFFDB313F)),
          const SizedBox(height: 16),
          const Text('Failed to load notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB7122A)),
            onPressed: () => ref.read(notificationStateProvider.notifier).loadNotifications(),
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Color _getBgColorForType(String type) {
    switch (type) {
      case 'new_order':
        return const Color(0xFFDB313F);
      case 'settlement_completed':
        return const Color(0xFFFD811A);
      case 'review_received':
        return const Color(0xFF00837c);
      default:
        return const Color(0xFFFFF0EF);
    }
  }

  Color _getIconColorForType(String type) {
    switch (type) {
      case 'new_order':
      case 'settlement_completed':
      case 'review_received':
        return Colors.white;
      default:
        return const Color(0xFFB7122A);
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'new_order':
        return Icons.priority_high;
      case 'settlement_completed':
        return Icons.payments;
      case 'review_received':
        return Icons.star;
      case 'menu_reminder':
        return Icons.restaurant_menu;
      default:
        return Icons.notifications;
    }
  }
}
