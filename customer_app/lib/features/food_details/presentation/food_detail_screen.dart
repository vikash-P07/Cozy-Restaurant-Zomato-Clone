import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../restaurants/data/food_model.dart';
import 'food_details_provider.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  final int foodId;

  const FoodDetailScreen({
    super.key,
    required this.foodId,
  });

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(foodDetailsProvider(widget.foodId));
    final notifier = ref.read(foodDetailsProvider(widget.foodId).notifier);
    final food = state.food;

    if (state.isLoading && food == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (food == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail')),
        body: Center(child: Text(state.errorMessage ?? 'Food item not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(food.name),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.share_2),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Item link copied to clipboard!')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Food Image
            Hero(
              tag: 'food-img-${food.id}',
              child: Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey.shade100,
                child: food.image.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: food.image,
                        fit: BoxFit.cover,
                        errorWidget: (c, url, err) => const Icon(LucideIcons.soup, size: 64, color: Colors.grey),
                      )
                    : Center(
                        child: Text(food.image, style: const TextStyle(fontSize: 96)),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. Badges & Title
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          border: Border.all(color: food.isVeg ? Colors.green : Colors.red, width: 1.5),
                        ),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: food.isVeg ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (food.isBestseller)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
                          child: const Text('BESTSELLER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(food.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('From ${food.restaurantName} • ${food.estimatedDeliveryTime} mins delivery', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text('${food.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(width: 4),
                      Text('(${food.reviewsCount} reviews)', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                      const SizedBox(width: 16),
                      const Icon(LucideIcons.flame, color: Colors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text('${food.calories} kcal', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(food.description, style: const TextStyle(fontSize: 13, color: Colors.grey)),

                  const Divider(height: 32),

                  // 3. Sizing Variants
                  if (state.variants.isNotEmpty) ...[
                    const Text('Select Variant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...state.variants.map((v) {
                      final isSelected = state.selectedVariant?.id == v.id;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: isSelected ? AppColors.primary : Colors.grey,
                        ),
                        title: Text(v.name, style: const TextStyle(fontSize: 14)),
                        trailing: Text('₹${v.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () => notifier.selectVariant(v),
                      );
                    }),
                    const Divider(height: 32),
                  ],

                  // 4. Add-ons Choice
                  if (state.addons.isNotEmpty) ...[
                    const Text('Add-ons (Optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...state.addons.map((addon) {
                      final isChecked = state.selectedAddons.contains(addon.id);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          isChecked ? Icons.check_box : Icons.check_box_outline_blank,
                          color: isChecked ? AppColors.primary : Colors.grey,
                        ),
                        title: Text(addon.name, style: const TextStyle(fontSize: 14)),
                        trailing: Text('+₹${addon.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () => notifier.toggleAddon(addon.id),
                      );
                    }),
                    const Divider(height: 32),
                  ],

                  // 5. Spice Level Selector
                  const Text('Select Spice Level', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['Mild', 'Medium', 'Hot', 'Extra Hot'].map((level) {
                      final isSelected = state.selectedSpiceLevel == level;
                      return ChoiceChip(
                        label: Text(level),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) notifier.setSpiceLevel(level);
                        },
                        selectedColor: AppColors.primary.withValues(alpha: 0.15),
                        labelStyle: TextStyle(
                          color: isSelected ? AppColors.primary : Colors.grey,
                          fontSize: 12,
                        ),
                      );
                    }).toList(),
                  ),

                  const Divider(height: 32),

                  // 6. Custom notes input
                  const Text('Custom Instructions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    onChanged: notifier.updateNotes,
                    maxLines: 2,
                    maxLength: 250,
                    decoration: const InputDecoration(
                      hintText: 'Less spicy, no onions, extra sauce...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: SafeArea(
        child: Container(
          color: Theme.of(context).cardColor,
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Quantity Counter
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      onPressed: () => notifier.updateQuantity(-1),
                    ),
                    Text('${state.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      onPressed: () => notifier.updateQuantity(1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Add To Cart CTA
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final detail = ref.read(foodDetailsProvider(widget.foodId)).food;
                    if (detail != null) {
                      ref.read(cartProvider.notifier).addToCart(
                            FoodModel(
                              id: detail.id,
                              restaurantId: detail.restaurantId,
                              name: detail.name,
                              description: detail.description,
                              price: detail.price,
                              discountPrice: detail.discountPrice,
                              image: detail.image,
                              isVeg: detail.isVeg,
                              isBestseller: detail.isBestseller,
                              preparationTime: detail.preparationTime,
                              isFavorite: detail.isFavorite,
                            ),
                          );
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${food.name} customized and added to cart!')),
                    );
                    context.pop();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Add to Cart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text('₹${state.totalPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
