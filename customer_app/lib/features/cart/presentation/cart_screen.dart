import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../presentation/cart_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponController = TextEditingController();
  final _tipController = TextEditingController();
  final _instructionsController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    _tipController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    ref.read(cartProvider.notifier).applyCoupon(_couponController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    final groupedItems = <String, Map<int, CartItem>>{};
    cartState.items.forEach((foodId, item) {
      final rName = item.food.restaurantName;
      if (!groupedItems.containsKey(rName)) {
        groupedItems[rName] = {};
      }
      groupedItems[rName]![foodId] = item;
    });

    final showEmptyCart = cartState.items.isEmpty && cartState.savedForLaterItems.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          if (cartState.items.isNotEmpty)
            IconButton(
              icon: const Icon(LucideIcons.trash_2, color: AppColors.error),
              onPressed: () => cartNotifier.clearCart(),
            )
        ],
      ),
      body: showEmptyCart
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.shopping_bag, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Add items from restaurants to get started', style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => context.go('/home'),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
                      child: const Text('Browse Restaurants'),
                    )
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Cart Items List Card
                  if (cartState.items.isNotEmpty) ...[
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cartState.items.length,
                        separatorBuilder: (_, index) => Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (context, index) {
                          final item = cartState.items.values.toList()[index];
                          final foodId = cartState.items.keys.toList()[index];
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: item.food.image.isNotEmpty
                                      ? Image.network(
                                          item.food.image,
                                          width: 76,
                                          height: 76,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            width: 76, height: 76,
                                            color: Colors.grey.shade100,
                                            child: const Icon(Icons.fastfood, color: Colors.grey, size: 32),
                                          ),
                                          loadingBuilder: (_, child, progress) => progress == null
                                              ? child
                                              : Container(
                                                  width: 76, height: 76,
                                                  color: Colors.grey.shade100,
                                                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                ),
                                        )
                                      : Container(
                                          width: 76, height: 76,
                                          color: Colors.grey.shade100,
                                          child: const Icon(Icons.fastfood, color: Colors.grey, size: 32),
                                        ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.food.name,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: -0.2),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(LucideIcons.store, size: 10, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              item.food.restaurantName,
                                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      if (item.variantName != null)
                                        Text('Size: ${item.variantName}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                      if (item.addonNames.isNotEmpty)
                                        Text('Add-ons: ${item.addonNames.join(', ')}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                      Text('Spice: ${item.spiceLevel}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                      const SizedBox(height: 8),
                                      Text(
                                        '₹${(item.unitPrice * item.quantity).toStringAsFixed(0)}',
                                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 15),
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 16,
                                        runSpacing: 6,
                                        children: [
                                          InkWell(
                                            onTap: () => cartNotifier.saveForLater(foodId),
                                            borderRadius: BorderRadius.circular(4),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(LucideIcons.bookmark, size: 12, color: Colors.grey.shade500),
                                                  const SizedBox(width: 4),
                                                  Text('Save For Later', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                                                ],
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => cartNotifier.removeFromCart(foodId),
                                            borderRadius: BorderRadius.circular(4),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(LucideIcons.trash, size: 12, color: Colors.red.shade400),
                                                  const SizedBox(width: 4),
                                                  Text('Remove', style: TextStyle(fontSize: 11, color: Colors.red.shade500, fontWeight: FontWeight.w500)),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.5), width: 1),
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(alpha: 0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () => cartNotifier.updateQuantity(foodId, -1),
                                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                          child: Icon(Icons.remove, color: AppColors.primary, size: 14),
                                        ),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
                                      ),
                                      InkWell(
                                        onTap: () => cartNotifier.updateQuantity(foodId, 1),
                                        borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                          child: Icon(Icons.add, color: AppColors.primary, size: 14),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 2. Saved For Later Section
                  if (cartState.savedForLaterItems.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      child: Text('Saved For Later', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cartState.savedForLaterItems.length,
                        separatorBuilder: (_, index) => Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (context, index) {
                          final item = cartState.savedForLaterItems.values.toList()[index];
                          final foodId = cartState.savedForLaterItems.keys.toList()[index];
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: item.food.image.isNotEmpty
                                      ? Image.network(
                                          item.food.image,
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            width: 64, height: 64,
                                            color: Colors.grey.shade100,
                                            child: const Icon(Icons.fastfood, color: Colors.grey, size: 28),
                                          ),
                                        )
                                      : Container(
                                          width: 64, height: 64,
                                          color: Colors.grey.shade100,
                                          child: const Icon(Icons.fastfood, color: Colors.grey, size: 28),
                                        ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.food.name,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: -0.2),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '₹${item.unitPrice.toStringAsFixed(0)}',
                                        style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => cartNotifier.moveToCart(foodId),
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(100, 36),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text('Move to Cart', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 3. Special Instructions text area
                  if (cartState.items.isNotEmpty) ...[
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: TextField(
                          controller: _instructionsController,
                          maxLength: 250,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Less Spicy, No Onion, Extra Sauce...',
                            labelText: 'Special Delivery Instructions',
                            labelStyle: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 4. Coupons Card
                  if (cartState.items.isNotEmpty) ...[
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Apply Coupon / Offer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _couponController,
                                    decoration: InputDecoration(
                                      hintText: 'Enter WELCOME50',
                                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade300),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade300),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: _applyPromo,
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    minimumSize: const Size(90, 44),
                                  ),
                                  child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                                )
                              ],
                            ),
                            if (cartState.successMessage != null && cartState.couponCode.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle_outline, color: Colors.green, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(cartState.successMessage!, style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w500)),
                                    ),
                                  ],
                                ),
                              ),
                            if (cartState.errorMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline, color: AppColors.error, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(cartState.errorMessage!, style: const TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w500)),
                                    ),
                                  ],
                                ),
                              )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 5. Delivery Tips Card
                  if (cartState.items.isNotEmpty) ...[
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Delivery Partner Tip', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [20.0, 30.0, 50.0].map((tip) {
                                final isSelected = cartState.deliveryTip == tip;
                                return ChoiceChip(
                                  label: Text('₹${tip.toStringAsFixed(0)}'),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) cartNotifier.setDeliveryTip(tip);
                                  },
                                  selectedColor: AppColors.primary.withValues(alpha: 0.15),
                                  backgroundColor: Colors.grey.shade50,
                                  side: BorderSide(
                                    color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSelected ? AppColors.primary : Colors.grey.shade700,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 12,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 6. Bill Summary Card
                  if (cartState.items.isNotEmpty) ...[
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Bill Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 16),
                            _buildBillRow('Item Subtotal', '₹${cartState.subtotal.toStringAsFixed(2)}'),
                            _buildBillRow('Delivery Partner Fee', '₹${cartState.deliveryFee.toStringAsFixed(2)}'),
                            _buildBillRow('Packaging Charges', '₹${cartState.packagingCharges.toStringAsFixed(2)}'),
                            _buildBillRow('Platform Fee', '₹${cartState.platformFee.toStringAsFixed(2)}'),
                            _buildBillRow('GST & Restaurant Charges (5%)', '₹${cartState.taxAmount.toStringAsFixed(2)}'),
                            if (cartState.deliveryTip > 0)
                              _buildBillRow('Delivery Tip', '₹${cartState.deliveryTip.toStringAsFixed(2)}'),
                            if (cartState.discountAmount > 0)
                              _buildBillRow('Coupon Discount', '-₹${cartState.discountAmount.toStringAsFixed(2)}', color: Colors.green),
                            const Divider(height: 24, thickness: 1),
                            _buildBillRow('Grand Total', '₹${cartState.total.toStringAsFixed(2)}', isBold: true),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    ElevatedButton(
                      onPressed: () => context.push('/address?fromCart=true'),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Proceed to Checkout'),
                          SizedBox(width: 8),
                          Icon(LucideIcons.arrow_right, size: 18),
                        ],
                      ),
                    ),
                  ],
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
