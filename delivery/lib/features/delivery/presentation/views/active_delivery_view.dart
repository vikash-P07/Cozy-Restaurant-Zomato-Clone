import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../state/active_delivery_notifier.dart';
import 'pickup_navigation_view.dart';
import 'restaurant_arrival_view.dart';
import 'pickup_confirmation_view.dart';
import 'delivery_navigation_view.dart';
import 'customer_arrival_view.dart';
import 'delivery_confirmation_view.dart';
import 'delivery_success_view.dart';
import 'failed_delivery_view.dart';

class ActiveDeliveryView extends ConsumerWidget {
  const ActiveDeliveryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activeDeliveryNotifierProvider);

    if (state.status == ActiveDeliveryStatus.loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state.status == ActiveDeliveryStatus.error) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFB7122A),
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Active Delivery'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/dashboard'),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text(state.errorMessage ?? 'An error occurred loading delivery details'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref.read(activeDeliveryNotifierProvider.notifier).fetchActiveDelivery(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final delivery = state.delivery;

    // If no active delivery, go back to dashboard
    if (state.status == ActiveDeliveryStatus.idle || delivery == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFB7122A),
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Active Delivery'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/dashboard'),
          ),
        ),
        body: const Center(
          child: Text('No active delivery found.'),
        ),
      );
    }

    // Switch view based on step
    switch (delivery.deliveryStep) {
      case 'navigate_to_restaurant':
        return const PickupNavigationView();
      case 'pickup_confirmation':
        return const RestaurantArrivalView();
      case 'pickup_otp':
        return const PickupConfirmationView();
      case 'navigate_to_customer':
        return const DeliveryNavigationView();
      case 'delivery_confirmation':
        return const CustomerArrivalView();
      case 'delivery_otp':
        return const DeliveryConfirmationView();
      case 'success':
        return const DeliverySuccessView();
      case 'failed':
        return const FailedDeliveryView();
      default:
        return const PickupNavigationView();
    }
  }
}
