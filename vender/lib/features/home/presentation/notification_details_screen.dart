import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../data/models/notification_models.dart';
import '../providers/notification_providers.dart';
import 'orders_queue_screen.dart';
import 'earnings_dashboard_screen.dart';
import 'reviews_dashboard_screen.dart';
import 'menu_dashboard_screen.dart';

class NotificationDetailsScreen extends ConsumerWidget {
  final NotificationModel notification;

  const NotificationDetailsScreen({super.key, required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : Colors.white,
      appBar: AppBar(
        title: const Text('Notification Detail', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB7122A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB7122A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Tags & Time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDB313F),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    notification.priority == 'high' ? 'HIGH PRIORITY' : notification.type.replaceAll('_', ' ').toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(notification.createdAt, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            Text(notification.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF271717))),
            const SizedBox(height: 16),

            // Message Container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Text(
                notification.message,
                style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF5B403F)),
              ),
            ),
            const SizedBox(height: 20),

            // Related Item Card (if actionType is available)
            if (notification.actionType != null && notification.actionType != 'system')
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0EF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E5E5)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB7122A).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_getIconForAction(notification.actionType), color: const Color(0xFFB7122A)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Related ${_capitalize(notification.actionType!)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF271717))),
                          Text(notification.actionId != null ? 'ID: #${notification.actionId}' : 'Tap to open details', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFFB7122A)),
                  ],
                ),
              ),

            // Primary Action Button (Deep Linking)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB7122A),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.visibility, color: Colors.white, size: 18),
              label: Text(_getButtonTextForAction(notification.actionType), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              onPressed: () => _handleDeepLink(context),
            ),
            const SizedBox(height: 12),

            // Archive & Delete Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.archive, size: 16, color: Color(0xFF271717)),
                    label: const Text('Archive', style: TextStyle(color: Color(0xFF271717), fontWeight: FontWeight.bold)),
                    onPressed: () {
                      ref.read(notificationStateProvider.notifier).markAsRead(notification.id);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notification archived')));
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFD32F2F)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.delete, size: 16, color: Color(0xFFD32F2F)),
                    label: const Text('Delete', style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
                    onPressed: () {
                      ref.read(notificationStateProvider.notifier).deleteNotification(notification.id);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notification deleted')));
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForAction(String? action) {
    switch (action) {
      case 'order':
        return Icons.receipt_long;
      case 'earnings':
        return Icons.account_balance_wallet;
      case 'review':
        return Icons.star;
      case 'menu':
        return Icons.restaurant_menu;
      default:
        return Icons.notifications;
    }
  }

  String _getButtonTextForAction(String? action) {
    switch (action) {
      case 'order':
        return 'View Order Details';
      case 'earnings':
        return 'View Earnings & Payouts';
      case 'review':
        return 'View Customer Review';
      case 'menu':
        return 'Go to Menu';
      default:
        return 'View Target Area';
    }
  }

  String _capitalize(String s) => s[0].toUpperCase() + s.substring(1);

  void _handleDeepLink(BuildContext context) {
    switch (notification.actionType) {
      case 'order':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersQueueScreen()));
        break;
      case 'earnings':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsDashboardScreen()));
        break;
      case 'review':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewsDashboardScreen()));
        break;
      case 'menu':
        Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuDashboardScreen()));
        break;
      default:
        Navigator.pop(context);
        break;
    }
  }
}
