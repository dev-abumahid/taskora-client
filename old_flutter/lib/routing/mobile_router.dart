import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/login_screen.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/mobile_auth_confirm_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/mobile_check_email_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/mobile_forgot_password_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/mobile_signup_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/mobile_verify_email_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/mobile/splash_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/general_conversation_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/message_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/support_conversation_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/mobile/warning_conversation_page.dart';
import 'package:service_marketplace_au_frontend/features/common/in_app_delete_account/view/mobile/in_app_delete_account_screen.dart';
import 'package:service_marketplace_au_frontend/features/common/mobile/mobile_help_and_support_view.dart';
import 'package:service_marketplace_au_frontend/features/common/mobile/mobile_safety_view.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/contact_us_content.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/gst_information_content.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/help_center_content.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/faq_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/about_us_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/insurance_policy_content.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/privacy_policy_content.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/sections/terms_of_service_content.dart';
import 'package:service_marketplace_au_frontend/features/notification/view/mobile/notification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/mobile/bank_account_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/mobile/notification_settings_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/mobile/password_setting_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/mobile/provider_certification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/mobile/provider_settings_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/bids/view/mobile/provider_bid_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/bids/view/mobile/provider_bids_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/view/mobile/provider_booking_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/view/mobile/provider_bookings_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/view/mobile/provider_home_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/view/mobile/provider_job_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/view/mobile/provider_payment_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/view/mobile/provider_payments_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/provider_profile/view/mobile/provider_profile_edit_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/view/mobile/provider_refund_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/view/mobile/provider_refund_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/view/mobile/provider_refund_reject_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/view/mobile/provider_service_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/view/mobile/provider_services_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/mobile/business_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/mobile/identity_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/mobile/police_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/mobile/provider_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/mobile/selfie_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/verification/view/mobile/work_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/mobile/account_settings_screen.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/view/mobile/my_bookings_screen.dart';
import 'package:service_marketplace_au_frontend/features/seeker/browse_providers/view/mobile/all_providers_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/categories/view/mobile/seeker_categories_screen.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/view/mobile/favourite_providers_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_details/view/mobile/provider_details_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service/active_bidding/view/mobile/active_bidding_screen.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/mobile/cancel_subscription_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/mobile/edit_service_details_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/mobile/service_details_screen.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/mobile/service_review_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/wallet_rewards/view/mobile/seeker_wallet_mobile_screen.dart'; // [Added on 29 Oct 2026]
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/view/mobile/provider_wallet_mobile_screen.dart';
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/view/mobile/provider_withdrawal_wallet_mobile_screen.dart'; // [Added on 29 Oct 2026]
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/provider_mobile_sell.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/pending_snackbar_listener.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../features/landing/model/category_model.dart';
import '../features/seeker/bids/view/mobile/bids_screen.dart';
import '../features/seeker/home/view/mobile/seeker_home_screen.dart';
import '../features/seeker/service/create_service/view/mobile/create_service_screen.dart';
import '../features/seeker/service/payments/view/mobile/service_payments_screen.dart';
import '../features/seeker/service/services/view/mobile/services_screen.dart';
import '../shared/layouts/seeker_mobile_sell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _providerHomeNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'providerHomeNav');
final GlobalKey<NavigatorState> _providerBidsNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'providerBidsNav');
final GlobalKey<NavigatorState> _providerServicesNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'providerServicesNav');
final GlobalKey<NavigatorState> _providerChatNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'providerChatNav');

final GlobalKey<NavigatorState> _seekerHomeNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'seekerHomeNav');
final GlobalKey<NavigatorState> _seekerServicesNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'seekerServicesNav');
final GlobalKey<NavigatorState> _seekerChatNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'seekerChatNav');
final GlobalKey<NavigatorState> _seekerSettingsNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'seekerSettingsNav');

class _RouterAuthNotifier extends ChangeNotifier {
  late final StreamSubscription<sb.AuthState> _sub;
  bool _disposed = false;
  bool _routerReady = false;

  _RouterAuthNotifier() {
    _sub = sb.Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      if (!_routerReady || _disposed || AuthRepository.isCompletingOAuth.value) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    });
    AuthRepository.isCompletingOAuth.addListener(_onOAuthLockChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_disposed) return;
        _routerReady = true;
        notifyListeners();
      });
    });
  }

  void _onOAuthLockChanged() {
    if (!_routerReady || _disposed || AuthRepository.isCompletingOAuth.value) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    AuthRepository.isCompletingOAuth.removeListener(_onOAuthLockChanged);
    _sub.cancel();
    super.dispose();
  }
}

final _routerAuthNotifier = _RouterAuthNotifier();

bool _isSeekerDashboardRoute(String path) {
  return path.startsWith('/seeker') ||
      path.startsWith('/chat') ||
      path == '/notifications' ||
      path == '/settings';
}

bool _isProviderDashboardRoute(String path) => path.startsWith('/provider');

final mobileRouter = GoRouter(
  initialLocation: '/',
  // Start at splash screen
  navigatorKey: _rootNavigatorKey,
  refreshListenable: _routerAuthNotifier,
  debugLogDiagnostics: kDebugMode,
  redirect: (context, state) {
    log(state.uri.toString(), name: 'mobileRouter.redirect');

    final user = sb.Supabase.instance.client.auth.currentUser;
    final isAuthenticated = user != null;
    final path = state.uri.path;

    final isSeekerRoute = _isSeekerDashboardRoute(path);
    final isProviderRoute = _isProviderDashboardRoute(path);
    final isProtected = isSeekerRoute || isProviderRoute;

    if (isProtected && !isAuthenticated) {
      final encoded = Uri.encodeComponent(state.uri.toString());
      final role = isProviderRoute ? 'provider' : 'seeker';
      return '${RouteNames.login}?redirectTo=$encoded&initialRole=$role';
    }

    // Skip splash if already authenticated? Or wait until splash finishes.
    // Splash screen generally just shows logo and buttons, but for logged in users,
    // it could redirect to home. Let's let the splash page buttons handle login/register.
    // If they go to '/' and are authenticated, send them to their dashboard.
    if ((path == '/' ||
            path == RouteNames.login ||
            path == RouteNames.register) &&
        isAuthenticated) {
      if (AuthRepository.isCompletingOAuth.value) return null;
      final redirectTo = state.uri.queryParameters['redirectTo'];
      final decodedRedirect = (redirectTo != null && redirectTo.isNotEmpty)
          ? Uri.decodeComponent(redirectTo)
          : user.userMetadata?['pending_redirect_to'] as String?;

      final userRole =
          user.userMetadata?['role'] as String? ?? AppConstants.roleSeeker;
      return AuthRepository.resolvePostAuthDestination(
        redirectTo: decodedRedirect,
        role: userRole,
      );
    }

    return null;
  },
  routes: [...authRoutes, ...providerRoutes, ...seekerRoutes, ...commonRoutes],
);

//[AUTH PAGE ROUTES]-------------------------------------------------------
final authRoutes = [
  GoRoute(path: '/', builder: (context, state) => const SplashPage()),
  GoRoute(
    path: RouteNames.login,
    builder: (context, state) {
      final queryRedirectTo = state.uri.queryParameters['redirectTo'];
      final initialEmail = state.uri.queryParameters['email'];
      return PendingSnackbarListener(
        child: LoginScreen(
          redirectTo: queryRedirectTo,
          initialEmail: initialEmail,
        ),
      );
    },
  ),
  GoRoute(
    path: RouteNames.register,
    builder: (context, state) {
      final extra = state.extra as Map<String, dynamic>?;
      final queryRoleRaw = state.uri.queryParameters['initialRole'];
      final roleRaw = (queryRoleRaw != null && queryRoleRaw.isNotEmpty)
          ? queryRoleRaw
          : extra?['initialRole'];
      final initialRole = roleRaw is AuthRole
          ? roleRaw
          : roleRaw == 'AuthRole.provider' || roleRaw == 'provider'
          ? AuthRole.provider
          : roleRaw == 'AuthRole.seeker' || roleRaw == 'seeker'
          ? AuthRole.seeker
          : null;
      final queryRedirectTo = state.uri.queryParameters['redirectTo'];
      final redirectTo = (queryRedirectTo != null && queryRedirectTo.isNotEmpty)
          ? queryRedirectTo
          : extra?['redirectTo'] as String?;

      return MobileSignupPage(redirectTo: redirectTo, initialRole: initialRole);
    },
  ),
  GoRoute(
    path: RouteNames.forgotPassword,
    builder: (context, state) => const MobileForgotPasswordPage(),
  ),
  GoRoute(
    path: '/auth/reset',
    builder: (context, state) {
      String? code = state.uri.queryParameters['code'] ??
          Uri.base.queryParameters['code'];
      String? tokenHash =
          state.uri.queryParameters['token_hash'] ??
          Uri.base.queryParameters['token_hash'];
      String? type =
          state.uri.queryParameters['type'] ?? Uri.base.queryParameters['type'];
      if (Uri.base.hasFragment) {
        try {
          final fragUri = Uri.parse(Uri.base.fragment);
          code ??= fragUri.queryParameters['code'];
          tokenHash ??= fragUri.queryParameters['token_hash'];
          type ??= fragUri.queryParameters['type'];
        } catch (_) {}
      }
      return MobileForgotPasswordPage(
        isRecovery: true,
        recoveryCode: code,
        tokenHash: tokenHash,
        type: type,
      );
    },
  ),
  GoRoute(
    path: '/check-email',
    builder: (context, state) {
      final email = state.extra as String? ?? '';
      return MobileCheckEmailPage(email: email);
    },
  ),
  GoRoute(
    path: '/verify-email',
    builder: (context, state) {
      final email = state.extra as String? ?? '';
      return MobileVerifyEmailPage(email: email);
    },
  ),
  GoRoute(
    path: '/auth/confirm',
    builder: (context, state) {
      String? tokenHash =
          state.uri.queryParameters['token_hash'] ??
          Uri.base.queryParameters['token_hash'];
      String? code =
          state.uri.queryParameters['code'] ??
          Uri.base.queryParameters['code'];
      String? type =
          state.uri.queryParameters['type'] ?? Uri.base.queryParameters['type'];
      if (Uri.base.hasFragment) {
        try {
          final fragUri = Uri.parse(Uri.base.fragment);
          tokenHash ??= fragUri.queryParameters['token_hash'];
          code ??= fragUri.queryParameters['code'];
          type ??= fragUri.queryParameters['type'];
        } catch (_) {}
      }
      return MobileAuthConfirmPage(
        tokenHash: tokenHash,
        code: code,
        type: type,
      );
    },
  ),
];

//[PROVIDER PAGE ROUTES]-------------------------------------------------------
final providerRoutes = <RouteBase>[
  /// Provider Persistent Bottom Navigation Shell Routes
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        ProviderMobileShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        navigatorKey: _providerHomeNavKey,
        routes: [
          GoRoute(
            path: RouteNames.providerHome,
            builder: (context, state) => const ProviderHomePage(),
            routes: [
              GoRoute(
                path: 'job-details/:jobId',
                builder: (context, state) {
                  final jobId = state.pathParameters['jobId'] ?? '';
                  return ProviderJobDetailsPage(jobId: jobId);
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        navigatorKey: _providerBidsNavKey,
        routes: [
          GoRoute(
            path: RouteNames.providerBids,
            builder: (context, state) => const ProviderBidsPage(),
            routes: [
              GoRoute(
                path: 'bid-details/:jobId',
                builder: (context, state) {
                  final jobId = state.pathParameters['jobId'] ?? '';
                  return ProviderBidDetailsPage(jobId: jobId);
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        navigatorKey: _providerServicesNavKey,
        routes: [
          GoRoute(
            path: RouteNames.providerMyServices,
            builder: (context, state) => const ProviderServicesPage(),
            routes: [
              GoRoute(
                path: 'service-details/:serviceId',
                builder: (context, state) {
                  final serviceId = state.pathParameters['serviceId'] ?? '';
                  return ProviderServiceDetailsPage(serviceId: serviceId);
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        navigatorKey: _providerChatNavKey,
        routes: [
          GoRoute(
            path: RouteNames.providerChat,
            builder: (context, state) => const MessagePage(),
          ),
        ],
      ),
    ],
  ),

  /// Provider Profile Settings Routes
  GoRoute(
    path: RouteNames.providerSettings,
    builder: (context, state) => const ProviderSettingsPage(),
    routes: [
      GoRoute(
        path: RouteNames.providerProfileEdit,
        builder: (context, state) => const ProviderProfileEditPage(),
      ),

      /// Provider Verification and Checking Routes
      GoRoute(
        path: RouteNames.providerVerification,
        builder: (context, state) => const ProviderVerificationPage(),
        routes: [
          GoRoute(
            path: RouteNames.providerBusinessVerify,
            builder: (context, state) => const BusinessVerificationPage(),
          ),

          GoRoute(
            path: RouteNames.providerIdentityVerify,
            builder: (context, state) => const IdentityVerificationPage(),
          ),

          GoRoute(
            path: RouteNames.providerSelfieVerify,
            builder: (context, state) => const SelfieVerificationPage(),
          ),

          GoRoute(
            path: RouteNames.providerWorkVerify,
            builder: (context, state) => const WorkVerificationPage(),
          ),

          GoRoute(
            path: RouteNames.providerPoliceVerify,
            builder: (context, state) => const PoliceVerificationPage(),
          ),
        ],
      ),

      GoRoute(
        path: RouteNames.providerCertification,
        builder: (context, state) => const ProviderCertificationPage(),
      ),
      GoRoute(
        path: RouteNames.providerPasswordSetting,
        builder: (context, state) => const PasswordSettingPage(),
      ),
      GoRoute(
        path: RouteNames.providerBankDetails,
        builder: (context, state) => const BankAccountDetailsPage(),
      ),
      GoRoute(
        path: RouteNames.providerNotificationSettings,
        builder: (context, state) => const NotificationSettingsPage(),
      ),
    ],
  ),

  /// Provider Payments Page Routes
  GoRoute(
    path: RouteNames.providerPayment,
    builder: (context, state) => const ProviderPaymentsPage(),
    routes: [
      GoRoute(
        path: RouteNames.providerPaymentDetails,
        builder: (context, state) {
          final jobId = state.pathParameters['jobId'] ?? '';
          return ProviderPaymentDetailsPage(jobId: jobId, status: 'Pending');
        },
      ),
    ],
  ),

  // [Added on 29 Oct 2026 - Provider Rewards & Bonuses]
  GoRoute(
    path: RouteNames.providerWallet,
    builder: (context, state) => const ProviderWalletMobileScreen(),
  ),
  GoRoute(
    path: RouteNames.providerWithdrawalWallet,
    builder: (context, state) =>
        const ProviderWithdrawalWalletMobileScreen(),
  ),

  /// Provider Refund Page Routes
  GoRoute(
    path: RouteNames.providerRefundRequest,
    builder: (context, state) => const ProviderRefundPage(),
    routes: [
      GoRoute(
        path: RouteNames.providerRefundRequestDetails,
        builder: (context, state) {
          final refundId = state.pathParameters['refundId'] ?? '';
          return ProviderRefundDetailsPage(refundId: refundId);
        },
      ),

      GoRoute(
        path: RouteNames.providerRefundRequestReject,
        builder: (context, state) {
          final refundId = state.pathParameters['refundId'] ?? '';
          return ProviderRefundRejectPage(refundId: refundId);
        },
      ),
    ],
  ),

  /// Provider Booking Page Routes
  GoRoute(
    path: RouteNames.providerBookings,
    builder: (context, state) => const ProviderBookingsPage(),
    routes: [
      GoRoute(
        path: RouteNames.providerBookingDetails,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? '';
          return ProviderBookingDetailsPage(bookingId: bookingId);
        },
      ),
    ],
  ),
];

GoRoute _seekerServiceDetailRoute({required String path}) {
  return GoRoute(
    path: path,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? (state.extra as String? ?? '');
      return ServiceDetailsScreen(id: id);
    },
    routes: [
      GoRoute(
        path: 'edit-service-details',
        builder: (context, state) {
          final serviceId = state.pathParameters['id'] ?? '';
          return EditServiceDetailsPage(serviceId: serviceId);
        },
      ),
      GoRoute(
        path: 'service-review/:providerName/:serviceName',
        builder: (context, state) {
          final serviceId = state.pathParameters['id'] ?? '';
          final providerName = Uri.decodeComponent(
            state.pathParameters['providerName'] ?? '',
          );
          final serviceName = Uri.decodeComponent(
            state.pathParameters['serviceName'] ?? '',
          );
          return ServiceReviewPage(
            serviceId: serviceId,
            providerName: providerName,
            serviceName: serviceName,
          );
        },
      ),
      GoRoute(
        path: 'cancel-subscription',
        builder: (context, state) {
          final serviceId = state.pathParameters['id'] ?? '';
          return CancelSubscriptionPage(serviceId: serviceId);
        },
      ),
      GoRoute(
        path: 'bids',
        builder: (context, state) {
          final serviceId =
              state.pathParameters['id'] ?? (state.extra as String? ?? '');
          return BidsScreen(serviceId: serviceId);
        },
      ),
    ],
  );
}

//[SEEKER PAGE ROUTES]-------------------------------------------------------
final seekerRoutes = <RouteBase>[
  /// Seeker Persistent Bottom Navigation Shell Routes
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        SeekerMobileShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        navigatorKey: _seekerHomeNavKey,
        routes: [
          GoRoute(
            path: RouteNames.seekerHome,
            builder: (context, state) => const SeekerHomeScreen(),
            routes: [
              GoRoute(
                path: 'active-bidding',
                builder: (context, state) => const ActiveBiddingScreen(),
              ),
              GoRoute(
                path: 'categories',
                builder: (context, state) => const SeekerCategoriesScreen(),
              ),
              GoRoute(
                path: 'browse-providers',
                builder: (context, state) {
                  final query = state.extra as String?;
                  return AllProvidersPage(query: query);
                },
              ),
              GoRoute(
                path: 'provider/:providerId',
                builder: (context, state) {
                  final providerId = state.pathParameters['providerId'] ?? '';
                  return ProviderDetailsPage(providerId: providerId);
                },
              ),
              _seekerServiceDetailRoute(path: 'service/:id'),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        navigatorKey: _seekerServicesNavKey,
        routes: [
          GoRoute(
            path: RouteNames.seekerServices,
            builder: (context, state) => const ServicesScreen(),
            routes: [_seekerServiceDetailRoute(path: ':id')],
          ),
        ],
      ),
      StatefulShellBranch(
        navigatorKey: _seekerChatNavKey,
        routes: [
          GoRoute(
            path: RouteNames.seekerChat,
            builder: (context, state) => const MessagePage(),
          ),
        ],
      ),
      StatefulShellBranch(
        navigatorKey: _seekerSettingsNavKey,
        routes: [
          GoRoute(
            path: RouteNames.settings,
            builder: (context, state) => AccountSettingsScreen(),
          ),
        ],
      ),
    ],
  ),

  /// Browse All Provider for Mobile (root fallback)
  GoRoute(
    path: RouteNames.browseProviders,
    builder: (context, state) {
      final query = state.extra as String?;

      return AllProvidersPage(query: query);
    },
  ),

  /// Favourite Providers for Mobile
  GoRoute(
    path: RouteNames.providerFavouritesProfile,
    builder: (context, state) => FavouriteProvidersPage(),
  ),

  GoRoute(
    path: RouteNames.providerProfile,
    builder: (context, state) {
      final providerId = state.pathParameters['providerId'] ?? '';
      return ProviderDetailsPage(providerId: providerId);
    },
  ),

  GoRoute(
    path: RouteNames.seekerActiveBidding,
    builder: (context, state) => const ActiveBiddingScreen(),
  ),

  GoRoute(
    path: RouteNames.postTask,
    builder: (context, state) {
      final a = state.extra as CategoryItemModel?;

      return CreateServiceScreen(selectedCategory: a);
    },
  ),

  /// All Categories for Mobile Seeker (root fallback)
  GoRoute(
    path: RouteNames.categories,
    builder: (context, state) => const SeekerCategoriesScreen(),
  ),

  GoRoute(
    path: RouteNames.taskBidding,
    builder: (context, state) {
      final serviceId =
          state.pathParameters['taskId'] ?? (state.extra as String? ?? '');

      return BidsScreen(serviceId: serviceId);
    },
  ),

  GoRoute(
    path: RouteNames.seekerPayment,
    builder: (context, state) => const ServicePaymentsScreen(),
    routes: [_seekerServiceDetailRoute(path: 'service/:id')],
  ),

  // [Added on 29 Oct 2026 - Seeker Rewards & Wallet]
  GoRoute(
    path: RouteNames.seekerWallet,
    builder: (context, state) => const SeekerWalletMobileScreen(),
  ),

  GoRoute(
    path: RouteNames.helpAndSupport,
    builder: (context, state) => const MobileHelpAndSupportView(),
  ),
  GoRoute(
    path: RouteNames.safety,
    builder: (context, state) => const MobileSafetyView(),
  ),
  GoRoute(path: AppRoutes.faq, builder: (context, state) => const FaqPage()),
  ShellRoute(
    builder: (context, state, child) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black,
              size: 20,
            ),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        body: SafeArea(child: SingleChildScrollView(child: child)),
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.helpCentre,
        builder: (context, state) => const HelpCenterContent(),
      ),
      GoRoute(
        path: AppRoutes.contactUs,
        builder: (context, state) => const ContactUsContent(),
      ),
      GoRoute(
        path: AppRoutes.aboutUs,
        builder: (context, state) => const AboutUsPage(),
      ),
      GoRoute(
        path: AppRoutes.termsOfService,
        builder: (context, state) => const TermsOfServiceContent(),
      ),
      GoRoute(
        path: AppRoutes.insurancePolicy,
        builder: (context, state) => const InsurancePolicyContent(),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        builder: (context, state) => const PrivacyPolicyContent(),
      ),
      GoRoute(
        path: AppRoutes.gstInformation,
        builder: (context, state) => const GstInformationContent(),
      ),
    ],
  ),

  GoRoute(
    path: RouteNames.seekerBookings,
    builder: (context, state) => const MyBookingsScreen(),
  ),
];

//[COMMON PAGE ROUTES]-------------------------------------------------------
final commonRoutes = <RouteBase>[
  /// General Conversation Page Routes
  GoRoute(
    path: RouteNames.chatGeneralConversation,
    builder: (context, state) {
      final conversationId = state.pathParameters['conversationId'] ?? '';
      return GeneralConversationPage(conversationId: conversationId);
    },
  ),

  /// Warning Thread Conversation Page Routes
  GoRoute(
    path: RouteNames.chatWarningConversation,
    builder: (context, state) {
      final threadId = state.pathParameters['threadId'] ?? '';
      return WarningConversationPage(threadId: threadId);
    },
  ),

  /// Support Conversation Page Routes
  GoRoute(
    path: RouteNames.chatSupportConversation,
    builder: (context, state) {
      final ticketId = state.pathParameters['ticketId'] ?? '';
      return SupportConversationPage(ticketId: ticketId);
    },
  ),

  /// Provider Notification Routes
  GoRoute(
    path: RouteNames.providerNotifications,
    builder: (context, state) => const NotificationPage(),
  ),

  GoRoute(
    path: RouteNames.notifications,
    builder: (context, state) => const NotificationPage(),
  ),

  GoRoute(
    path: RouteNames.deleteAccount,
    builder: (context, state) => const InAppDeleteAccountScreen(),
  ),
];
