import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/presentation/home_provider.dart';

class SavedAddressesScreen extends ConsumerWidget {
  final bool fromCart;

  const SavedAddressesScreen({
    super.key,
    required this.fromCart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final homeNotifier = ref.read(homeProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Addresses'),
        centerTitle: true,
      ),
      body: homeState.savedAddresses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.map_pin, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'No saved addresses yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add an address to make checkout faster',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: homeState.savedAddresses.length,
              itemBuilder: (context, index) {
                final address = homeState.savedAddresses[index];
                IconData icon = LucideIcons.map_pin;
                if (address.tag.toLowerCase() == 'home') {
                  icon = LucideIcons.house;
                } else if (address.tag.toLowerCase() == 'work') {
                  icon = LucideIcons.briefcase;
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(icon, color: AppColors.primary),
                    ),
                    title: Row(
                      children: [
                        Text(
                          address.tag,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(width: 8),
                        if (homeState.currentAddress?.id == address.id)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: const Text(
                              'DEFAULT',
                              style: TextStyle(color: Colors.green, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        address.formattedAddress,
                        style: const TextStyle(fontSize: 13, color: Colors.black87),
                      ),
                    ),
                    trailing: fromCart
                        ? const Icon(LucideIcons.chevron_right, color: Colors.grey)
                        : IconButton(
                            icon: const Icon(LucideIcons.trash_2, color: Colors.redAccent, size: 20),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete Address?'),
                                  content: const Text('Are you sure you want to delete this saved address?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        homeNotifier.deleteAddress(address.id ?? 0);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Address deleted successfully'),
                                            duration: Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                    onTap: () {
                      if (fromCart) {
                        // Deliver to this address
                        homeNotifier.changeAddress(address);
                        context.push('/checkout?address=${Uri.encodeComponent(address.formattedAddress)}');
                      } else {
                        // Set as current default address
                        homeNotifier.changeAddress(address);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Default address set to: ${address.tag}'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: () => context.push('/address/add?fromCart=$fromCart'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.plus, size: 20),
                SizedBox(width: 8),
                Text('Add New Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
