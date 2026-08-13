import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import 'notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  void _showSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(notificationProvider);
            final notifier = ref.read(notificationProvider.notifier);
            final s = state.settings;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Notification Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Order Updates', style: TextStyle(fontSize: 13)),
                      value: s.orderNotifications,
                      activeTrackColor: AppColors.primary,
                      onChanged: (_) => notifier.toggleSetting('orders'),
                    ),
                    SwitchListTile(
                      title: const Text('Offers & Promos', style: TextStyle(fontSize: 13)),
                      value: s.offerNotifications,
                      activeTrackColor: AppColors.primary,
                      onChanged: (_) => notifier.toggleSetting('offers'),
                    ),
                    SwitchListTile(
                      title: const Text('Payment Transactions', style: TextStyle(fontSize: 13)),
                      value: s.paymentNotifications,
                      activeTrackColor: AppColors.primary,
                      onChanged: (_) => notifier.toggleSetting('payments'),
                    ),
                    SwitchListTile(
                      title: const Text('COZY Wallet Surcharges', style: TextStyle(fontSize: 13)),
                      value: s.walletNotifications,
                      activeTrackColor: AppColors.primary,
                      onChanged: (_) => notifier.toggleSetting('wallet'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationProvider);
    final notifier = ref.read(notificationProvider.notifier);

    // Filters notifications based on tab and query
    final filtered = state.notifications.where((n) {
      final matchesTab = state.selectedTab == 'All' || n.type == state.selectedTab.toLowerCase();
      final matchesQuery = state.searchQuery.isEmpty ||
          n.title.toLowerCase().contains(state.searchQuery.toLowerCase()) ||
          n.description.toLowerCase().contains(state.searchQuery.toLowerCase());
      return matchesTab && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.settings),
            onPressed: () => _showSettings(context, ref),
          ),
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'read') notifier.markAllRead();
              if (val == 'clear') notifier.clearAll();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'read', child: Text('Mark all as read', style: TextStyle(fontSize: 13))),
              const PopupMenuItem(value: 'clear', child: Text('Clear all', style: TextStyle(fontSize: 13, color: AppColors.error))),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          // 1. Search Box
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: notifier.updateSearch,
              decoration: const InputDecoration(
                hintText: 'Search notifications...',
                prefixIcon: Icon(LucideIcons.search, size: 18),
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),

          // 2. Filter Tabs
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Orders', 'Offers', 'Payments', 'Wallet'].map((tab) {
                final isSelected = state.selectedTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(tab),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) notifier.selectTab(tab);
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // 3. List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.bell_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          state.searchQuery.isNotEmpty ? 'No matches found' : 'No notifications yet',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return Dismissible(
                        key: Key('notif-${item.id}'),
                        onDismissed: (_) => notifier.deleteNotification(item.id),
                        background: Container(
                          color: AppColors.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(LucideIcons.trash, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            onTap: () => notifier.markRead(item.id),
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(alpha: item.isRead ? 0.05 : 0.15),
                              child: Icon(
                                _getIcon(item.type),
                                color: AppColors.primary.withValues(alpha: item.isRead ? 0.4 : 1.0),
                                size: 18,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                if (!item.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                item.description,
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'orders':
        return LucideIcons.shopping_bag;
      case 'offers':
        return LucideIcons.badge_percent;
      case 'payments':
        return LucideIcons.credit_card;
      case 'wallet':
        return LucideIcons.wallet;
      default:
        return LucideIcons.bell;
    }
  }
}
