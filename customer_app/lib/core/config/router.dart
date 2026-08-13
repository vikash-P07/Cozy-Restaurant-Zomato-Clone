import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../theme/app_theme.dart';

// Import Screens
import '../../features/authentication/presentation/splash_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/restaurants/presentation/restaurant_detail_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/orders/presentation/tracking_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/food_details/presentation/food_detail_screen.dart';
import '../../features/payment/presentation/payment_screen.dart';
import '../../features/reviews/presentation/review_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/address/presentation/address_screen.dart';
import '../../features/address/presentation/saved_addresses_screen.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    int currentIndex = 0;
    if (location == '/search') {
      currentIndex = 1;
    } else if (location == '/cart') {
      currentIndex = 2;
    } else if (location == '/orders') {
      currentIndex = 3;
    } else if (location == '/profile') {
      currentIndex = 4;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/search');
              break;
            case 2:
              context.go('/cart');
              break;
            case 3:
              context.go('/orders');
              break;
            case 4:
              context.go('/profile');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.house),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.clipboard_list),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.user),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}


final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const SearchScreen(),
        ),
        GoRoute(
          path: '/cart',
          builder: (context, state) => const CartScreen(),
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) => const OrdersScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/profile/edit',
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: '/address',
          builder: (context, state) {
            final fromCart = state.uri.queryParameters['fromCart'] == 'true';
            return SavedAddressesScreen(fromCart: fromCart);
          },
        ),
        GoRoute(
          path: '/address/add',
          builder: (context, state) {
            final fromCart = state.uri.queryParameters['fromCart'] == 'true';
            return AddressScreen(fromCart: fromCart);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/restaurant/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        final name = state.extra as String? ?? 'Restaurant';
        return RestaurantDetailScreen(restaurantId: id, restaurantName: name);
      },
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, state) {
        final address = state.uri.queryParameters['address'] ?? '';
        final instructions = state.uri.queryParameters['instructions'] ?? '';
        return CheckoutScreen(deliveryAddress: address, deliveryInstructions: instructions);
      },
    ),
    GoRoute(
      path: '/tracking/:orderId',
      builder: (context, state) {
        final orderId = int.tryParse(state.pathParameters['orderId'] ?? '') ?? 0;
        final amount = state.uri.queryParameters['amount'] ?? '0';
        return TrackingScreen(orderId: orderId, amount: double.tryParse(amount) ?? 0.0);
      },
    ),
    GoRoute(
      path: '/food/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
        return FoodDetailScreen(foodId: id);
      },
    ),
    GoRoute(
      path: '/payment/:orderId',
      builder: (context, state) {
        final orderId = int.tryParse(state.pathParameters['orderId'] ?? '') ?? 0;
        final amount = double.tryParse(state.uri.queryParameters['amount'] ?? '0.0') ?? 0.0;
        return PaymentScreen(orderId: orderId, amount: amount);
      },
    ),
    GoRoute(
      path: '/review/:orderId',
      builder: (context, state) {
        final orderId = int.tryParse(state.pathParameters['orderId'] ?? '') ?? 0;
        return ReviewScreen(orderId: orderId);
      },
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      path: '/wallet',
      builder: (context, state) => const WalletScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
