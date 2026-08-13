import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/splash_screen.dart';
import '../../features/authentication/presentation/welcome_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/otp_screen.dart';
import '../../features/authentication/presentation/checking_session_screen.dart';
import '../../features/authentication/presentation/approval_pending_screen.dart';
import '../../features/authentication/presentation/account_rejected_screen.dart';
import '../../features/authentication/presentation/internet_error_screen.dart';
import '../../features/home/presentation/main_navigation_screen.dart';
import '../../features/home/presentation/order_detail_screen.dart';
import '../../features/authentication/presentation/registration_welcome_screen.dart';
import '../../features/authentication/presentation/restaurant_info_screen.dart';
import '../../features/authentication/presentation/address_details_screen.dart';
import '../../features/authentication/presentation/legal_documents_screen.dart';
import '../../features/authentication/presentation/restaurant_branding_screen.dart';
import '../../features/authentication/presentation/bank_details_screen.dart';
import '../../features/authentication/presentation/review_submit_screen.dart';
import '../../features/authentication/presentation/registration_success_screen.dart';
import '../../features/home/presentation/edit_location_screen.dart';


final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/welcome',
      name: 'welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/otp',
      name: 'otp',
      builder: (context, state) {
        final phone = state.extra as String? ?? '';
        return OtpVerificationScreen(phoneNumber: phone);
      },
    ),
    GoRoute(
      path: '/checking-session',
      name: 'checking-session',
      builder: (context, state) => const CheckingSessionScreen(),
    ),
    GoRoute(
      path: '/approval-pending',
      name: 'approval-pending',
      builder: (context, state) => const ApprovalPendingScreen(),
    ),
    GoRoute(
      path: '/account-rejected',
      name: 'account-rejected',
      builder: (context, state) => const AccountRejectedScreen(),
    ),
    GoRoute(
      path: '/internet-error',
      name: 'internet-error',
      builder: (context, state) => const InternetErrorScreen(),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const MainNavigationScreen(),
    ),
    GoRoute(
      path: '/register/welcome',
      name: 'register-welcome',
      builder: (context, state) => const RegistrationWelcomeScreen(),
    ),
    GoRoute(
      path: '/register/info',
      name: 'register-info',
      builder: (context, state) => const RestaurantInfoScreen(),
    ),
    GoRoute(
      path: '/register/address',
      name: 'register-address',
      builder: (context, state) => const AddressDetailsScreen(),
    ),
    GoRoute(
      path: '/register/documents',
      name: 'register-documents',
      builder: (context, state) => const LegalDocumentsScreen(),
    ),
    GoRoute(
      path: '/register/branding',
      name: 'register-branding',
      builder: (context, state) => const RestaurantBrandingScreen(),
    ),
    GoRoute(
      path: '/register/bank',
      name: 'register-bank',
      builder: (context, state) => const BankDetailsScreen(),
    ),
    GoRoute(
      path: '/register/review',
      name: 'register-review',
      builder: (context, state) => const ReviewSubmitScreen(),
    ),
    GoRoute(
      path: '/register/success',
      name: 'register-success',
      builder: (context, state) => const RegistrationSuccessScreen(),
    ),
    GoRoute(
      path: '/order-detail',
      name: 'order-detail',
      builder: (context, state) {
        final orderId = state.extra as int;
        return OrderDetailScreen(orderId: orderId);
      },
    ),
    GoRoute(
      path: '/edit-location',
      name: 'edit-location',
      builder: (context, state) => const EditLocationScreen(),
    ),
  ],
);
