import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../data/home_models.dart';
import 'home_provider.dart';

class AddressBottomSheet extends ConsumerWidget {
  const AddressBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          const Text(
            'Select Delivery Location',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          // Current GPS Location Button
          ListTile(
            leading: const Icon(LucideIcons.locate, color: AppColors.primary),
            title: const Text('Use Current Location', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            subtitle: const Text('Using GPS to find your address'),
            contentPadding: EdgeInsets.zero,
            onTap: () {
              ref.read(homeProvider.notifier).refreshLocation();
              Navigator.pop(context);
            },
          ),
          const Divider(),
          const SizedBox(height: 8),
          
          const Text(
            'Saved Addresses',
            style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          
          // List of Saved Addresses
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: homeState.savedAddresses.length,
              itemBuilder: (context, index) {
                final addr = homeState.savedAddresses[index];
                IconData tagIcon = LucideIcons.house;
                if (addr.tag.toLowerCase() == 'work') {
                  tagIcon = LucideIcons.briefcase;
                } else if (addr.tag.toLowerCase() == 'other') {
                  tagIcon = LucideIcons.map_pin;
                }

                final isSelected = homeState.currentAddress?.formattedAddress == addr.formattedAddress;

                return ListTile(
                  leading: Icon(tagIcon, color: isSelected ? AppColors.primary : Colors.grey),
                  title: Text(
                    addr.tag,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.primary : null,
                    ),
                  ),
                  subtitle: Text(addr.formattedAddress, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: isSelected ? const Icon(LucideIcons.check, color: AppColors.primary, size: 18) : null,
                  contentPadding: EdgeInsets.zero,
                  onTap: () {
                    ref.read(homeProvider.notifier).changeAddress(addr);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          
          // Mock Custom Address Search/Input
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // Simulating adding a custom address
              final customAddr = AddressModel(
                city: 'Delhi',
                pincode: '110001',
                formattedAddress: 'Connaught Place, New Delhi, 110001',
                latitude: 28.6304,
                longitude: 77.2177,
                tag: 'Other',
              );
              ref.read(homeProvider.notifier).changeAddress(customAddr);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              foregroundColor: AppColors.primary,
              elevation: 0,
            ),
            child: const Text('Select Mock Address (New Delhi)'),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
