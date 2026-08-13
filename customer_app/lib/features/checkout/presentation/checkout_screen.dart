import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../orders/presentation/orders_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final String deliveryAddress;
  final String deliveryInstructions;

  const CheckoutScreen({
    super.key,
    required this.deliveryAddress,
    required this.deliveryInstructions,
  });

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final String _deliveryOption = 'Deliver Now';
  late final TextEditingController _instructionsController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _instructionsController = TextEditingController(text: widget.deliveryInstructions);
    _addressController = TextEditingController(text: widget.deliveryAddress);
  }

  @override
  void dispose() {
    _addressController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _placeOrder(String paymentMethod) async {
    final cart = ref.read(cartProvider);
    if (cart.items.isEmpty) return;

    final restaurantId = cart.items.values.first.food.restaurantId;
    final address = _addressController.text.trim();

    // Empty address is allowed; backend will automatically use user's default saved address.

    await ref.read(cartProvider.notifier).checkout(
      restaurantId: restaurantId,
      paymentMethod: paymentMethod,
      deliveryAddress: address,
      deliveryInstructions: _instructionsController.text.trim(),
      deliveryOption: _deliveryOption == 'Deliver Now' ? 'now' : 'scheduled',
    );

    if (!mounted) return;

    final nextCart = ref.read(cartProvider);
    if (nextCart.lastPlacedOrderId != null) {
      final orderId = nextCart.lastPlacedOrderId!;
      final amount = nextCart.lastPlacedOrderAmount ?? cart.total;

      // Clear cart after successful order
      ref.read(cartProvider.notifier).clearCart();

      // Refresh orders list in background so Orders tab shows new order
      ref.invalidate(ordersProvider);

      // Show Success then navigate to payment / tracking
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          icon: const Icon(LucideIcons.circle_check, color: AppColors.success, size: 48),
          title: const Text('Order Placed! 🎉'),
          content: Text(nextCart.successMessage ?? 'Your order #$orderId has been placed.\nYou can track your order status in the Orders tab.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/orders');
              },
              child: const Text('Track Order'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/payment/$orderId?amount=$amount');
              },
              child: const Text('Proceed to Payment'),
            ),
          ],
        ),
      );
    } else if (nextCart.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(nextCart.errorMessage!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: cartState.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.shopping_bag, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Cart is Empty', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Add items from a restaurant to proceed to checkout.',
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/home'),
                      icon: const Icon(LucideIcons.arrow_left, size: 18),
                      label: const Text('Browse Restaurants'),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Delivery Address Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(LucideIcons.map_pin, color: AppColors.primary, size: 20),
                              SizedBox(width: 8),
                              Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(_addressController.text, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                          if (_instructionsController.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Note: ${_instructionsController.text}', style: const TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Detailed Surcharges breakdown
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Order Bill Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 16),
                          _buildBillRow('Subtotal', '₹${cartState.subtotal.toStringAsFixed(0)}'),
                          _buildBillRow('Delivery Fee', '₹${cartState.deliveryFee.toStringAsFixed(0)}'),
                          _buildBillRow('Packaging Fee', '₹${cartState.packagingCharges.toStringAsFixed(0)}'),
                          _buildBillRow('Platform Surcharge', '₹${cartState.platformFee.toStringAsFixed(0)}'),
                          _buildBillRow('GST Taxes (5%)', '₹${cartState.taxAmount.toStringAsFixed(0)}'),
                          if (cartState.deliveryTip > 0)
                            _buildBillRow('Rider Tip', '₹${cartState.deliveryTip.toStringAsFixed(0)}'),
                          if (cartState.discountAmount > 0)
                            _buildBillRow('Coupon Discount', '-₹${cartState.discountAmount.toStringAsFixed(0)}', color: Colors.green),
                          const Divider(height: 24, thickness: 1),
                          _buildBillRow('Payable Grand Total', '₹${cartState.total.toStringAsFixed(0)}', isBold: true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  const Text('Select Payment Method',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),

                  // Pay on Delivery
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: cartState.isSubmitting
                          ? null
                          : () => _placeOrder('Cash on Delivery'),
                      icon: const Icon(LucideIcons.banknote, size: 20),
                      label: const Text('Pay on Delivery',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.green.shade700,
                        side: BorderSide(color: Colors.green.shade400, width: 2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Pay Now
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: cartState.isSubmitting
                          ? null
                          : () => _placeOrder('Online'),
                      icon: cartState.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(LucideIcons.credit_card, size: 20),
                      label: Text(
                        cartState.isSubmitting
                            ? 'Placing Order...'
                            : 'Pay Now  ₹${cartState.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }



  Widget _buildBillRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        ],
      ),
    );
  }
}
