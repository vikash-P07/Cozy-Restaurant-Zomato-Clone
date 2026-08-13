import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../data/order_model.dart';
import 'orders_provider.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Refresh orders when screen opens
    Future.microtask(() => ref.read(ordersProvider.notifier).loadOrders());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Container(
            color: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.surfaceDark 
                : Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(
                  text: 'Active',
                  icon: ordersState.activeOrders.isNotEmpty
                      ? Badge(
                          label: Text('${ordersState.activeOrders.length}'),
                          child: const Icon(LucideIcons.clock, size: 16),
                        )
                      : const Icon(LucideIcons.clock, size: 16),
                ),
                const Tab(text: 'Completed', icon: Icon(LucideIcons.circle_check, size: 16)),
                const Tab(text: 'Cancelled', icon: Icon(LucideIcons.circle_x, size: 16)),
              ],
            ),
          ),
          Expanded(
            child: ordersState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _ActiveOrdersTab(orders: ordersState.activeOrders),
                      _CompletedOrdersTab(orders: ordersState.completedOrders),
                      _CancelledOrdersTab(orders: ordersState.cancelledOrders),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Active Orders Tab ─────────────────────────────────────────────────────
class _ActiveOrdersTab extends ConsumerWidget {
  final List<OrderModel> orders;
  const _ActiveOrdersTab({required this.orders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return _EmptyState(
        icon: LucideIcons.clock,
        title: 'No Active Orders',
        subtitle: 'Place an order and track it here',
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(ordersProvider.notifier).loadOrders(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (_, i) => _ActiveOrderCard(order: orders[i]),
      ),
    );
  }
}

class _ActiveOrderCard extends ConsumerWidget {
  final OrderModel order;
  const _ActiveOrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildRestaurantImage(order.restaurant.image),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.restaurant.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '#${order.orderCode}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _StatusChip(status: order.status),
              ],
            ),
            const Divider(height: 20),

            // Order Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoItem(
                  icon: LucideIcons.indian_rupee,
                  label: '₹${order.amount.toStringAsFixed(0)}',
                ),
                _InfoItem(
                  icon: LucideIcons.credit_card,
                  label: order.paymentMethod,
                ),
                _InfoItem(
                  icon: LucideIcons.calendar,
                  label: _formatDate(order.createdAt),
                ),
              ],
            ),

            if (order.eta != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(LucideIcons.timer, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text('ETA: ${order.eta}',
                      style: const TextStyle(color: AppColors.primary, fontSize: 12)),
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        context.push('/tracking/${order.id}?amount=${order.amount}'),
                    icon: const Icon(LucideIcons.map_pin, size: 16),
                    label: const Text('Track Order'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 40),
                    ),
                  ),
                ),
                if (order.isCancellable) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _confirmCancel(context, ref, order),
                    icon: const Icon(LucideIcons.x, size: 16),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(0, 40),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(
      BuildContext context, WidgetRef ref, OrderModel order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success = await ref
          .read(ordersProvider.notifier)
          .cancelOrder(order.id, reason: 'Cancelled by customer');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success ? 'Order cancelled' : 'Failed to cancel order'),
          backgroundColor: success ? Colors.green : Colors.red,
        ));
      }
    }
  }
}

// ── Completed Orders Tab ──────────────────────────────────────────────────
class _CompletedOrdersTab extends ConsumerWidget {
  final List<OrderModel> orders;
  const _CompletedOrdersTab({required this.orders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return _EmptyState(
        icon: LucideIcons.circle_check,
        title: 'No Completed Orders',
        subtitle: 'Your delivered orders will appear here',
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(ordersProvider.notifier).loadOrders(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (_, i) => _CompletedOrderCard(order: orders[i]),
      ),
    );
  }
}

class _CompletedOrderCard extends StatelessWidget {
  final OrderModel order;
  const _CompletedOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildRestaurantImage(order.restaurant.image),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.restaurant.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('#${order.orderCode}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                      Text('₹${order.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ],
                  ),
                ),
                const Icon(LucideIcons.circle_check,
                    color: Colors.green, size: 24),
              ],
            ),
            if (order.createdAt != null) ...[
              const SizedBox(height: 8),
              Text('Delivered on: ${_formatDate(order.createdAt)}',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.push('/review/${order.id}'),
                    icon: const Icon(LucideIcons.star, size: 16),
                    label: const Text('Rate & Review'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(LucideIcons.refresh_cw, size: 16),
                    label: const Text('Reorder'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 38),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Cancelled Orders Tab ──────────────────────────────────────────────────
class _CancelledOrdersTab extends ConsumerWidget {
  final List<OrderModel> orders;
  const _CancelledOrdersTab({required this.orders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return _EmptyState(
        icon: LucideIcons.circle_x,
        title: 'No Cancelled Orders',
        subtitle: 'Cancelled orders will appear here',
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(ordersProvider.notifier).loadOrders(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (_, i) => _CancelledOrderCard(order: orders[i]),
      ),
    );
  }
}

class _CancelledOrderCard extends StatelessWidget {
  final OrderModel order;
  const _CancelledOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildRestaurantImage(order.restaurant.image),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.restaurant.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('#${order.orderCode}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                      Text('₹${order.amount.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                _StatusChip(status: order.status),
              ],
            ),
            if (order.cancellationReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.info, size: 14, color: Colors.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Reason: ${order.cancellationReason}',
                        style: const TextStyle(
                            color: Colors.red, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (order.refundStatus != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(LucideIcons.refresh_cw,
                      size: 14, color: Colors.orange),
                  const SizedBox(width: 6),
                  Text('Refund: ${order.refundStatus}',
                      style: const TextStyle(
                          color: Colors.orange, fontSize: 12)),
                  if (order.refundAmount != null &&
                      order.refundAmount! > 0) ...[
                    const SizedBox(width: 8),
                    Text('₹${order.refundAmount!.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Shared Helpers ────────────────────────────────────────────────────────

Widget _buildRestaurantImage(String? imageUrl) {
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return Image.network(
      imageUrl,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      errorBuilder: (_, e, s) => _imagePlaceholder(),
    );
  }
  return _imagePlaceholder();
}

Widget _imagePlaceholder() => Container(
      width: 56,
      height: 56,
      color: Colors.grey.shade100,
      child:
          const Icon(LucideIcons.store, size: 28, color: Colors.grey),
    );

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
            color: colors.$2, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  (Color, Color) _statusColor(String s) {
    switch (s) {
      case 'Pending':
        return (Colors.orange.shade50, Colors.orange.shade700);
      case 'Restaurant Accepted':
      case 'Preparing':
        return (Colors.blue.shade50, Colors.blue.shade700);
      case 'Ready For Pickup':
      case 'Assigned To Driver':
      case 'Picked Up':
      case 'On The Way':
        return (Colors.purple.shade50, Colors.purple.shade700);
      case 'Delivered':
        return (Colors.green.shade50, Colors.green.shade700);
      case 'Cancelled':
      case 'Rejected':
        return (Colors.red.shade50, Colors.red.shade700);
      case 'Refunded':
        return (Colors.teal.shade50, Colors.teal.shade700);
      default:
        return (Colors.grey.shade100, Colors.grey.shade700);
    }
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: Colors.grey),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState(
      {required this.icon,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

String _formatDate(DateTime? dt) {
  if (dt == null) return 'N/A';
  return '${dt.day}/${dt.month}/${dt.year}';
}

