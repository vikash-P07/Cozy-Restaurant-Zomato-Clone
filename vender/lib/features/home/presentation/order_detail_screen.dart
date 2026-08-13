import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/constants.dart';
import '../../../core/services/cache/secure_storage_service.dart';
import '../../../core/services/location/maps_service.dart';
import '../../../core/theme/app_theme.dart';
import '../data/models/order_model.dart';
import '../providers/order_providers.dart';
import 'reject_dialog.dart';

class OrderDetailScreen extends ConsumerWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailsProvider(orderId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: orderAsync.when(
          data: (order) => Text(
            'Order #${order.orderCode}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          loading: () => const Text('Loading Details...'),
          error: (error, stackTrace) => const Text('Error'),
        ),
        actions: [
          IconButton(
            icon: Icon(
              LucideIcons.printer,
              color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: orderAsync.when(
        data: (order) => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status & Timeline Tracker
                    _buildTrackingSection(order, isDark),
                    const SizedBox(height: 16),

                    // Customer & Address Row
                    _buildCustomerAddressBento(order, isDark),
                    const SizedBox(height: 16),

                    // Special Instructions
                    if (order.specialInstructions != null && order.specialInstructions!.isNotEmpty) ...[
                      _buildSpecialInstructions(order.specialInstructions!, isDark),
                      const SizedBox(height: 16),
                    ],

                    // Ordered Items List
                    _buildItemsList(order.items ?? [], isDark),
                    const SizedBox(height: 16),

                    // Financial summary card
                    _buildFinancialSummary(order, isDark),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            // Sticky Bottom Action Bar
            _buildStickyActionBar(context, ref, order, isDark),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => _buildErrorState(context, ref, err, isDark),
      ),
    );
  }

  Widget _buildTrackingSection(OrderModel order, bool isDark) {
    Color statusBgColor;
    Color statusTextColor;

    switch (order.status) {
      case 'Pending':
        statusBgColor = isDark ? AppColors.primary.withValues(alpha: 0.15) : const Color(0xFFFFDAD8);
        statusTextColor = AppColors.primary;
        break;
      case 'Preparing':
        statusBgColor = isDark ? const Color(0xFF006762).withValues(alpha: 0.15) : const Color(0xFFE6F7F6);
        statusTextColor = const Color(0xFF006762);
        break;
      case 'Ready For Pickup':
        statusBgColor = isDark ? AppColors.secondary.withValues(alpha: 0.15) : const Color(0xFFFFF0E6);
        statusTextColor = AppColors.secondary;
        break;
      case 'Delivered':
        statusBgColor = isDark ? AppColors.success.withValues(alpha: 0.15) : const Color(0xFFEBF7E5);
        statusTextColor = AppColors.success;
        break;
      case 'Cancelled':
      case 'Rejected':
        statusBgColor = isDark ? AppColors.error.withValues(alpha: 0.15) : const Color(0xFFFCEBEB);
        statusTextColor = AppColors.error;
        break;
      default:
        statusBgColor = isDark ? AppColors.warning.withValues(alpha: 0.15) : const Color(0xFFFFF7E6);
        statusTextColor = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Live Tracking',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.primary : AppColors.primary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusTextColor,
                  ),
                ),
              ),
            ],
          ),
          if (order.pickupOtp != null || order.deliveryOtp != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.white12 : const Color(0xFFD0E3FF),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (order.pickupOtp != null)
                    Column(
                      children: [
                        const Text(
                          'PICKUP OTP',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.pickupOtp!,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  if (order.pickupOtp != null && order.deliveryOtp != null)
                    Container(width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.3)),
                  if (order.deliveryOtp != null)
                    Column(
                      children: [
                        const Text(
                          'DELIVERY OTP',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.deliveryOtp!,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Custom Vertical Timeline
          if (order.timeline != null && order.timeline!.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.timeline!.length,
              itemBuilder: (context, index) {
                final h = order.timeline![index];
                final isLast = index == order.timeline!.length - 1;
                final isActive = isLast && order.status != 'Delivered' && order.status != 'Cancelled' && order.status != 'Rejected';

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline dots & connector lines
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive
                                ? AppColors.primary
                                : AppColors.success,
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.2),
                                      spreadRadius: 3,
                                    )
                                  ]
                                : null,
                          ),
                          child: Icon(
                            isActive ? Icons.more_horiz : Icons.check,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 32,
                            color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    // Timeline status messages
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.status,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isActive
                                  ? AppColors.primary
                                  : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            h.note ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          if (h.timeFormatted.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              h.timeFormatted,
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerAddressBento(OrderModel order, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;
        
        final customerCard = Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CUSTOMER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.customerName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    order.customerPhone ?? '+91 98765 43210',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.call, size: 16),
                      label: const Text('Call'),
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5)),
                        foregroundColor: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chat, size: 16),
                      label: const Text('Chat'),
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5)),
                        foregroundColor: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final addressCard = Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DELIVERY ADDRESS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                order.deliveryAddress,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 12),
              // Map Visualizer Widget
              OrderMapVisualizer(order: order),
            ],
          ),
        );

        if (isNarrow) {
          return Column(
            children: [
              customerCard,
              const SizedBox(height: 16),
              addressCard,
            ],
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: customerCard),
              const SizedBox(width: 16),
              Expanded(child: addressCard),
            ],
          );
        }
      },
    );
  }

  Widget _buildSpecialInstructions(String instructions, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : const Color(0xFFFFECEB), // Soft tertiary red container
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: isDark ? AppColors.primary : AppColors.primary,
            width: 4,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.info,
                size: 16,
                color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Special Instructions',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '"$instructions"',
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(List<OrderItemModel> items, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ORDERED ITEMS (${items.length})',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
          ),
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Veg / Non-Veg Indicator square
                  Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: item.isVeg ? AppColors.success : AppColors.error,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: item.isVeg ? AppColors.success : AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Item Name & Variant details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.quantity}x ${item.name}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        if (item.variant != null && item.variant!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.variant!,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    '₹${(item.price * item.quantity).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFinancialSummary(OrderModel order, bool isDark) {
    final financials = order.financials;
    if (financials == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
        ),
      ),
      child: Column(
        children: [
          _buildRow('Subtotal', financials.subtotal, isDark),
          const SizedBox(height: 8),
          _buildRow('Taxes', financials.tax, isDark),
          const SizedBox(height: 8),
          _buildRow('Delivery Fee', financials.deliveryFee, isDark),
          const SizedBox(height: 8),
          _buildRow('Platform Fee', financials.platformFee, isDark),
          const SizedBox(height: 8),
          _buildRow('Packaging Fee', financials.packagingFee, isDark),
          if (financials.deliveryTip > 0) ...[
            const SizedBox(height: 8),
            _buildRow('Delivery Tip', financials.deliveryTip, isDark),
          ],
          if (financials.discount > 0) ...[
            const SizedBox(height: 8),
            _buildRow('Discount Coupon', -financials.discount, isDark, textStyleColor: AppColors.success),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Grand Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              Text(
                '₹${financials.total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.primary : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                order.paymentStatus == 'Paid' ? Icons.check_circle : Icons.payment,
                size: 16,
                color: order.paymentStatus == 'Paid' ? AppColors.success : AppColors.warning,
              ),
              const SizedBox(width: 6),
              Text(
                order.paymentStatus == 'Paid' ? 'Paid Online' : 'Cash on Delivery (${order.paymentStatus})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: order.paymentStatus == 'Paid' ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, double val, bool isDark, {Color? textStyleColor}) {
    final prefix = val < 0 ? '-' : '';
    final absVal = val.abs();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
        Text(
          '$prefix₹${absVal.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textStyleColor ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          ),
        ),
      ],
    );
  }

  Widget _buildStickyActionBar(BuildContext context, WidgetRef ref, OrderModel order, bool isDark) {
    final isNew = order.status == 'Pending';
    final isAccepted = order.status == 'Restaurant Accepted';
    final isPreparing = order.status == 'Preparing';
    final isReady = order.status == 'Ready For Pickup';

    // Renders custom action button depending on order status
    Widget buttonWidget;

    if (isNew) {
      buttonWidget = Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _handleReject(context, ref, order),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE5E5E5)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Reject',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                await ref.read(ordersListProvider.notifier).acceptOrder(order.id);
                ref.invalidate(orderDetailsProvider(orderId));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Accept Order',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (isAccepted) {
      buttonWidget = ElevatedButton.icon(
        icon: const Icon(Icons.play_arrow, color: Colors.white),
        label: const Text('Start Preparing'),
        onPressed: () async {
          await ref.read(ordersListProvider.notifier).startPreparing(order.id, 20);
          ref.invalidate(orderDetailsProvider(orderId));
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else if (isPreparing) {
      buttonWidget = ElevatedButton.icon(
        icon: const Icon(Icons.check_box, color: Colors.white),
        label: const Text('Mark Ready For Pickup'),
        onPressed: () async {
          await ref.read(ordersListProvider.notifier).markReadyForPickup(order.id);
          ref.invalidate(orderDetailsProvider(orderId));
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary, // Orange color
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else if (isReady) {
      buttonWidget = Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : const Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5)),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.warning),
            ),
            const SizedBox(width: 10),
            Text(
              'Waiting for Rider Acceptance',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textSecondaryDark : Colors.black87,
              ),
            ),
          ],
        ),
      );
    } else if (['Assigned To Driver', 'Picked Up', 'On The Way'].contains(order.status)) {
      final riderName = order.rider?.name ?? 'Rider';
      buttonWidget = Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_run, color: AppColors.success),
            const SizedBox(width: 8),
            Text(
              'Rider Assigned: $riderName (${order.status})',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      );
    } else if (order.status == 'Delivered') {
      buttonWidget = Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            SizedBox(width: 8),
            Text(
              'Order Completed Successfully',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      );
    } else {
      buttonWidget = Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cancel, color: AppColors.error),
            const SizedBox(width: 8),
            Text(
              'Order Cancelled: ${order.cancellationReason ?? 'Reason unstated'}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: buttonWidget,
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, Object err, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber_rounded, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'Failed to Load Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              err.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.invalidate(orderDetailsProvider(orderId)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(140, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleReject(BuildContext context, WidgetRef ref, OrderModel order) async {
    final reason = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => RejectDialog(orderCode: order.orderCode),
    );

    if (reason != null) {
      try {
        await ref.read(ordersListProvider.notifier).rejectOrder(order.id, reason);
        ref.invalidate(orderDetailsProvider(order.id));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order #${order.orderCode} rejected.'),
              backgroundColor: Colors.black87,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to reject order. Try again.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}

class OrderMapVisualizer extends ConsumerStatefulWidget {
  final OrderModel order;
  const OrderMapVisualizer({super.key, required this.order});

  @override
  ConsumerState<OrderMapVisualizer> createState() => _OrderMapVisualizerState();
}

class _OrderMapVisualizerState extends ConsumerState<OrderMapVisualizer> {
  List<LatLng> _polylinePoints = [];
  bool _isLoadingRoute = true;
  double? _restaurantLat;
  double? _restaurantLng;

  @override
  void initState() {
    super.initState();
    _loadRestaurantAndRoute();
  }

  Future<void> _loadRestaurantAndRoute() async {
    try {
      final secureStorage = ref.read(secureStorageServiceProvider);
      final latStr = await secureStorage.read(AppConstants.restaurantLatitudeKey);
      final lngStr = await secureStorage.read(AppConstants.restaurantLongitudeKey);
      
      if (latStr != null && lngStr != null) {
        _restaurantLat = double.tryParse(latStr);
        _restaurantLng = double.tryParse(lngStr);
      }
      
      // Fallback coordinates (if onboarding was skipped or bypassed)
      _restaurantLat ??= 28.4089;
      _restaurantLng ??= 77.3178;

      final origin = LatLng(_restaurantLat!, _restaurantLng!);
      final destination = LatLng(widget.order.latitude, widget.order.longitude);
      
      final points = await ref.read(mapsServiceProvider).fetchRoutePoints(origin, destination);
      if (mounted) {
        setState(() {
          _polylinePoints = points;
          _isLoadingRoute = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingRoute = false;
        });
      }
    }
  }

  void _openGoogleNavigation() async {
    if (_restaurantLat == null || _restaurantLng == null) return;
    
    final originLat = _restaurantLat!;
    final originLng = _restaurantLng!;
    final destLat = widget.order.latitude;
    final destLng = widget.order.longitude;
    
    final urlString = 'https://www.google.com/maps/dir/?api=1&origin=$originLat,$originLng&destination=$destLat,$destLng&travelmode=driving';
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (_restaurantLat == null || _restaurantLng == null) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final restaurantLatLng = LatLng(_restaurantLat!, _restaurantLng!);
    final customerLatLng = LatLng(widget.order.latitude, widget.order.longitude);

    final markers = {
      Marker(
        markerId: const MarkerId('restaurant_location'),
        position: restaurantLatLng,
        infoWindow: const InfoWindow(title: 'Restaurant'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
      Marker(
        markerId: const MarkerId('delivery_location'),
        position: customerLatLng,
        infoWindow: const InfoWindow(title: 'Delivery Address'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    };

    final polylines = {
      if (_polylinePoints.isNotEmpty)
        Polyline(
          polylineId: const PolylineId('route'),
          points: _polylinePoints,
          color: AppColors.primary,
          width: 4,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.borderDark : const Color(0xFFE5E5E5),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _isLoadingRoute
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: restaurantLatLng,
                      zoom: 12,
                    ),
                    markers: markers,
                    polylines: polylines,
                    mapToolbarEnabled: true,
                    zoomControlsEnabled: true,
                    myLocationButtonEnabled: false,
                    compassEnabled: true,
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Distance: ${widget.order.distanceKm} km',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  'ETA: ${widget.order.eta}',
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: _openGoogleNavigation,
              icon: const Icon(Icons.navigation, size: 16),
              label: const Text('Navigate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }
}
