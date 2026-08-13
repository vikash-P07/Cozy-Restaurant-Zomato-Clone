import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/views/welcome_view.dart';
import '../../features/authentication/presentation/views/login_view.dart';
import '../../features/authentication/presentation/views/otp_verification_view.dart';
import '../../features/authentication/presentation/views/forgot_password_view.dart';
import '../../features/authentication/presentation/views/reset_password_view.dart';
import '../../features/authentication/presentation/views/pending_approval_view.dart';
import '../../features/authentication/presentation/views/account_rejected_view.dart';
import '../../features/registration/presentation/views/rider_registration_view.dart';
import '../../features/registration/presentation/views/verification_pending_view.dart';
import '../../features/registration/presentation/views/verification_rejected_view.dart';
import '../../features/delivery/presentation/views/splash_view.dart';
import '../../features/delivery/presentation/views/loading_view.dart';
import '../../features/delivery/presentation/views/no_internet_view.dart';
import '../../features/delivery/presentation/views/maintenance_view.dart';
import '../../features/delivery/presentation/views/force_update_view.dart';
import '../../features/navigation/main_nav_screen.dart';
import '../../features/requests/presentation/views/request_details_view.dart';
import '../../features/delivery/presentation/views/active_delivery_view.dart';
import '../../features/earnings/presentation/views/wallet_view.dart';
import '../../features/earnings/presentation/views/earnings_analytics_view.dart';
import '../../features/earnings/presentation/views/settlement_history_view.dart';
import '../../features/earnings/presentation/views/transaction_history_view.dart';
import '../../features/earnings/presentation/views/incentives_view.dart';
import '../../features/earnings/presentation/views/earnings_details_view.dart';
import '../../features/earnings/presentation/views/earnings_states_view.dart';
import '../../features/profile/presentation/views/personal_info_view.dart';
import '../../features/profile/presentation/views/vehicle_details_view.dart';
import '../../features/profile/presentation/views/documents_view.dart';
import '../../features/profile/presentation/views/bank_details_view.dart';
import '../../features/profile/presentation/views/settings_view.dart';
import '../../features/profile/presentation/views/help_support_view.dart';
import '../../features/profile/presentation/views/change_password_view.dart';
import '../../features/profile/presentation/views/profile_states_view.dart';
import '../../features/history/presentation/views/delivery_history_view.dart';
import '../../features/history/presentation/views/delivery_details_view.dart';
import '../../features/history/presentation/views/notifications_view.dart';
import '../../features/history/presentation/views/notification_detail_view.dart';
import '../../features/history/presentation/views/filters_search_view.dart';
import '../../features/history/presentation/views/history_states_view.dart';
import '../../features/performance/presentation/views/performance_dashboard_view.dart';
import '../../features/performance/presentation/views/ratings_reviews_view.dart';
import '../../features/performance/presentation/views/achievements_rewards_view.dart';
import '../../features/performance/presentation/views/statistics_goals_view.dart';
import '../../features/performance/presentation/views/performance_states_view.dart';

final goRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashView(),
    ),
    GoRoute(
      path: '/loading',
      builder: (context, state) => const LoadingView(),
    ),
    GoRoute(
      path: '/no-internet',
      builder: (context, state) => const NoInternetView(),
    ),
    GoRoute(
      path: '/maintenance',
      builder: (context, state) => const MaintenanceView(),
    ),
    GoRoute(
      path: '/force-update',
      builder: (context, state) => const ForceUpdateView(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeView(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginView(),
    ),
    GoRoute(
      path: '/otp-verification',
      builder: (context, state) {
        final phone = state.uri.queryParameters['phone'] ?? '';
        return OtpVerificationView(phone: phone);
      },
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordView(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        final email = state.uri.queryParameters['email'] ?? '';
        return ResetPasswordView(email: email);
      },
    ),
    GoRoute(
      path: '/pending-approval',
      builder: (context, state) => const PendingApprovalView(),
    ),
    GoRoute(
      path: '/account-rejected',
      builder: (context, state) => const AccountRejectedView(),
    ),
    GoRoute(
      path: '/register-wizard',
      builder: (context, state) => const RiderRegistrationView(),
    ),
    GoRoute(
      path: '/verification-pending',
      builder: (context, state) => const VerificationPendingView(),
    ),
    GoRoute(
      path: '/verification-rejected',
      builder: (context, state) => const VerificationRejectedView(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const MainNavScreen(),
    ),
    GoRoute(
      path: '/delivery-requests',
      builder: (context, state) => const MainNavScreen(),
    ),
    GoRoute(
      path: '/request-details',
      builder: (context, state) => const RequestDetailsView(),
    ),
    GoRoute(
      path: '/active-delivery',
      builder: (context, state) => const ActiveDeliveryView(),
    ),
    GoRoute(
      path: '/wallet',
      builder: (context, state) => const WalletView(),
    ),
    GoRoute(
      path: '/earnings/analytics',
      builder: (context, state) => const EarningsAnalyticsView(),
    ),
    GoRoute(
      path: '/settlement-history',
      builder: (context, state) => const SettlementHistoryView(),
    ),
    GoRoute(
      path: '/transaction-history',
      builder: (context, state) => const TransactionHistoryView(),
    ),
    GoRoute(
      path: '/incentives',
      builder: (context, state) => const IncentivesView(),
    ),
    GoRoute(
      path: '/earnings/details',
      builder: (context, state) {
        final earning = state.extra as Map<String, dynamic>;
        return EarningsDetailsView(earningItem: earning);
      },
    ),
    GoRoute(
      path: '/earnings/states-errors',
      builder: (context, state) => const EarningsStatesView(),
    ),
    GoRoute(
      path: '/personal-information',
      builder: (context, state) => const PersonalInfoView(),
    ),
    GoRoute(
      path: '/vehicle-details',
      builder: (context, state) => const VehicleDetailsView(),
    ),
    GoRoute(
      path: '/documents',
      builder: (context, state) => const DocumentsView(),
    ),
    GoRoute(
      path: '/bank-details',
      builder: (context, state) => const BankDetailsView(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsView(),
    ),
    GoRoute(
      path: '/help-support',
      builder: (context, state) => const HelpSupportView(),
    ),
    GoRoute(
      path: '/change-password',
      builder: (context, state) => const ChangePasswordView(),
    ),
    GoRoute(
      path: '/profile/states',
      builder: (context, state) => const ProfileStatesView(),
    ),
    GoRoute(
      path: '/delivery-history',
      builder: (context, state) => const DeliveryHistoryView(),
    ),
    GoRoute(
      path: '/delivery-details/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return DeliveryDetailsView(orderId: id);
      },
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsView(),
    ),
    GoRoute(
      path: '/notifications/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return NotificationDetailView(id: id);
      },
    ),
    GoRoute(
      path: '/search-filters',
      builder: (context, state) => const FiltersSearchView(),
    ),
    GoRoute(
      path: '/history/states',
      builder: (context, state) => const HistoryStatesView(),
    ),
    GoRoute(
      path: '/performance',
      builder: (context, state) => const PerformanceDashboardView(),
    ),
    GoRoute(
      path: '/ratings-reviews',
      builder: (context, state) => const RatingsReviewsView(),
    ),
    GoRoute(
      path: '/achievements-rewards',
      builder: (context, state) => const AchievementsRewardsView(),
    ),
    GoRoute(
      path: '/statistics-goals',
      builder: (context, state) => const StatisticsGoalsView(),
    ),
    GoRoute(
      path: '/performance/states',
      builder: (context, state) => const PerformanceStatesView(),
    ),
  ],
);

