import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/admin_chat_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/chat/view/widget/admin_conversation_view.dart';
import 'package:service_marketplace_au_frontend/features/admin/dashboard/view/web/admin_dashboard.dart';
import 'package:service_marketplace_au_frontend/features/admin/notification/view/web/bid_notification_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/payments/view/web/admin_payments.dart';
import 'package:service_marketplace_au_frontend/features/admin/reports/view/web/report_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/admin_providers.dart';
import 'package:service_marketplace_au_frontend/features/admin/seekers_providers/view/web/admin_seekers.dart';
import 'package:service_marketplace_au_frontend/features/admin/settings/view/web/admin_settings.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/view/web/admin_verification_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/view/web/admin_verification_details_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/view/web/admin_certification_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/verify/view/web/admin_certification_details_page.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/widgets/conversation_view.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/view/delete_account.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/insurance_policy.dart';
import 'package:service_marketplace_au_frontend/features/seeker/wallet_rewards/view/web/seeker_wallet_web_page.dart'; // [Added on 29 Oct 2026]
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/view/web/provider_wallet_web_page.dart'; // [Added on 29 Oct 2026]
import 'package:service_marketplace_au_frontend/features/provider/wallet_rewards/view/web/provider_withdrawal_wallet_web_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/admin_referral_overview_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/admin_referrals_list_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/admin_referral_rewards_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/admin_referral_fraud_flags_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/view/web/admin_referral_settings_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/view/web/admin_categories_page.dart';
import 'package:service_marketplace_au_frontend/features/payment/view/web/dialog/payment_actions.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/card_actions.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/view/web/refund_request_details.dart';
import 'package:service_marketplace_au_frontend/features/provider/refund_request/view/web/refund_request_view.dart';
import 'package:service_marketplace_au_frontend/features/provider/payment/view/web/provider_payment_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/booking/view/web/bookings_page.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/logged_in_nav_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/app/constants/auth_messages.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/auth_confirm_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/check_email_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/reset_password_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/verify_email_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/admin_login_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/auth_callback_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/web_login_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/web_signup_page.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_repository.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/chat/view/web/chat_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/browse_services_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/blog_page.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_article_page.dart';
import 'package:service_marketplace_au_frontend/features/admin/blog/admin_blog_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/about_us_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_program_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/become_provider_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/category_list_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/categories/view/mobile/seeker_categories_screen.dart';
import 'package:service_marketplace_au_frontend/features/common/category/view/web/category_details_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/contact_us_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/view/web/account_setting_provider_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/home/view/web/provider_home_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/gst_information_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/help_centre_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/faq_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/how_it_works_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/landing_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/privacy_policy_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/terms_of_service_page.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/trust_safety_page.dart';
import 'package:service_marketplace_au_frontend/features/notification/view/web/notification_page.dart';
import 'package:service_marketplace_au_frontend/features/payment/view/web/payment_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/view/web/my_bids_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/posted_tasks/view/web/my_services_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/account_setting_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/booking/view/web/seeker_bookings_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/active_bidding_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/bids/view/web/bids_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/favorites/view/web/seeker_favourites_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/browse_providers/view/web/browse_providers_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/provider_profile/view/web/provider_profile_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/view/web/seeker_home_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/view/web/post_task_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/posted_tasks/view/web/posted_task_page.dart';
import 'package:service_marketplace_au_frontend/features/seeker/service_details/view/web/service_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/view/web/provider_feed_details_page.dart';
import 'package:service_marketplace_au_frontend/features/provider/service/view/web/provider_feed_page.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/layouts/web_shell.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/pending_snackbar_listener.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorProviderKey =
    GlobalKey<NavigatorState>();

/// Listens to Supabase auth state changes so GoRouter re-evaluates its
/// redirect callback whenever the user logs in or out.
///
/// The [_routerReady] flag prevents auth events that fire during app startup
/// (e.g. the signedIn emitted when Supabase exchanges the PKCE ?code=) from
/// triggering a redirect re-evaluation while GoRouter is still sitting at
/// initialLocation ('/'). Without this guard the race causes deep-link routes
/// such as /auth/reset to be overwritten by the landing page.
///
/// Two post-frame callbacks are used so that GoRouter has at least two full
/// rendering cycles to navigate to the real browser URL before we start
/// reacting to auth events.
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

    // Wait two frames before enabling auth-driven redirect re-evaluation.
    // Frame 0 → GoRouter initialises and starts navigating to the browser URL.
    // Frame 1 → GoRouter completes the navigation to the real route.
    // After Frame 1 → safe to react to auth events.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_disposed) return;
        _routerReady = true;
        // One-shot re-evaluation so the redirect runs against the now-correct
        // route (e.g. to enforce auth guards on protected pages on hot-restart).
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

void _setPendingSnackbar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  try {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(pendingSnackbarProvider.notifier).set(message, isError: isError);
  } catch (_) {
    // ProviderScope may not be available during early startup.
  }
}

bool _isSeekerDashboardRoute(String path) {
  // Explicitly whitelist browse providers routes (even legacy ones) so guests can access them
  if (path.startsWith('/browse-providers') ||
      path.startsWith('/seeker/providers')) {
    return false;
  }
  return path.startsWith('/seeker') ||
      path.startsWith('/chat') ||
      path == '/notifications' ||
      path.startsWith('/settings');
}

bool _isProviderDashboardRoute(String path) => path.startsWith('/provider');

/// Returns true for admin dashboard routes (excludes the admin login page itself).
bool _isAdminDashboardRoute(String path) =>
    path.startsWith('/admin') && path != RouteNames.adminLogin;

final router = GoRouter(
  initialLocation: '/',
  navigatorKey: _rootNavigatorKey,
  // Re-evaluate redirect whenever Supabase auth state changes.
  refreshListenable: _routerAuthNotifier,
  redirect: (context, state) {
    // ── Supabase deep-link handler ───────────────────────────────────────────
    // Supabase strips the # fragment from redirectTo URLs, so email links land
    // on the real URL path (e.g. http://localhost:3000/auth/reset?code=xxx).
    // In Flutter web hash routing, GoRouter sees no hash → routes to '/'.
    // Read Uri.base to detect the real path and forward to the correct route.
    final baseUri = Uri.base;
    final supabaseCode = baseUri.queryParameters['code'];
    final supabaseTokenHash = baseUri.queryParameters['token_hash'];
    final supabaseType = baseUri.queryParameters['type'];

    if (state.uri.path == '/') {
      // 1. Password reset deep-link redirect
      if (baseUri.path == '/auth/reset' ||
          baseUri.fragment.startsWith('/auth/reset')) {
        if (supabaseCode != null) {
          return '/auth/reset?code=$supabaseCode';
        }
        if (supabaseTokenHash != null) {
          return '/auth/reset?token_hash=$supabaseTokenHash&type=${supabaseType ?? 'recovery'}';
        }
        return '/auth/reset';
      }

      // 2. Email confirmation deep-link redirect
      if (baseUri.path == '/auth/confirm' ||
          baseUri.fragment.startsWith('/auth/confirm')) {
        if (supabaseCode != null) {
          return '/auth/confirm?code=$supabaseCode';
        }
        if (supabaseTokenHash != null) {
          return '/auth/confirm?token_hash=$supabaseTokenHash&type=${supabaseType ?? 'email'}';
        }
        return '/auth/confirm';
      }

      // 3. Google OAuth callback deep-link redirect
      if (baseUri.path == '/auth/callback' ||
          baseUri.fragment.startsWith('/auth/callback')) {
        final err =
            baseUri.queryParameters['error_description'] ??
            baseUri.queryParameters['error'];
        if (err != null && err.isNotEmpty) {
          return '/auth/callback?error=${Uri.encodeComponent(err)}';
        }
        if (supabaseCode != null) {
          return '/auth/callback?code=$supabaseCode';
        }
        return '/auth/callback';
      }

      // 3. Fallback for token_hash landing directly on root
      if (supabaseTokenHash != null) {
        if (supabaseType == 'recovery') {
          return '/auth/reset?token_hash=$supabaseTokenHash&type=recovery';
        }
        return '/auth/confirm?token_hash=$supabaseTokenHash&type=${supabaseType ?? 'email'}';
      }
    }

    // ── Stripe deep-link handler ─────────────────────────────────────────────
    if (state.uri.path != '/cards' &&
        (baseUri.path == '/cards' || baseUri.path.endsWith('/cards'))) {
      final added = baseUri.queryParameters['added'];
      final cancelled = baseUri.queryParameters['cancelled'];
      final sessionId = baseUri.queryParameters['session_id'];
      final params = <String>[];
      if (added != null) params.add('added=$added');
      if (cancelled != null) params.add('cancelled=$cancelled');
      if (sessionId != null) params.add('session_id=$sessionId');
      final query = params.isNotEmpty ? '?${params.join('&')}' : '';
      return '/cards$query';
    }

    if (state.uri.path != '/checkout/success' &&
        (baseUri.path == '/checkout/success' ||
            baseUri.path.endsWith('/checkout/success'))) {
      return '/checkout/success';
    }

    if (state.uri.path != '/checkout/cancel' &&
        (baseUri.path == '/checkout/cancel' ||
            baseUri.path.endsWith('/checkout/cancel'))) {
      return '/checkout/cancel';
    }

    final user = sb.Supabase.instance.client.auth.currentUser;
    final isAuthenticated = user != null;
    final path = state.uri.path;

    final isSeekerRoute = _isSeekerDashboardRoute(path);
    final isProviderRoute = _isProviderDashboardRoute(path);
    final isAdminRoute = _isAdminDashboardRoute(path);

    // ── Unauthenticated guard ────────────────────────────────────────────────
    if (isAdminRoute && !isAuthenticated) {
      return RouteNames.adminLogin;
    }
    final isPublicPostTaskRoute = path == RouteNames.postTask;
    if ((isSeekerRoute || isProviderRoute) &&
        !isAuthenticated &&
        !isPublicPostTaskRoute) {
      final encoded = Uri.encodeComponent(state.uri.toString());
      final role = isProviderRoute ? 'provider' : 'seeker';
      return '${RouteNames.login}?redirectTo=$encoded&initialRole=$role';
    }

    // ── Role mismatch guard ─────────────────────────────────────────────────
    if (isAuthenticated) {
      final userRole = user.userMetadata?['role'] as String? ?? '';
      if (userRole.isNotEmpty) {
        // Block non-admins from admin routes.
        if (isAdminRoute && userRole != AppConstants.roleAdmin) {
          return RouteNames.landing;
        }
        // Redirect already-authenticated admin away from the admin login page.
        if (path == RouteNames.adminLogin &&
            userRole == AppConstants.roleAdmin) {
          return RouteNames.adminDashboard;
        }
        if (isSeekerRoute && userRole == AppConstants.roleProvider) {
          _setPendingSnackbar(
            context,
            AuthMessages.providerOnSeekerRoute,
            isError: true,
          );
          return RouteNames.providerHome;
        }
        if (isProviderRoute && userRole == AppConstants.roleSeeker) {
          _setPendingSnackbar(
            context,
            AuthMessages.seekerOnProviderRoute,
            isError: true,
          );
          return RouteNames.seekerHome;
        }

        // Redirect authenticated users away from the landing page to their dashboard
        if (path == '/') {
          if (userRole == AppConstants.roleAdmin) {
            return RouteNames.adminDashboard;
          }
          return userRole == AppConstants.roleProvider
              ? RouteNames.providerHome
              : RouteNames.seekerHome;
        }
      }
    }

    return null;
  },
  routes: [
    // Landing Page (Outside Shell)
    GoRoute(path: '/', builder: (context, state) => const LandingPage()),

    // Landing sub-pages (Outside Shell)
    GoRoute(
      path: RouteNames.categories,
      builder: (context, state) => const CategoryListPage(),
    ),
    GoRoute(
      path: RouteNames.seekerCategories,
      builder: (context, state) => const SeekerCategoriesScreen(),
    ),
    GoRoute(
      path: RouteNames.categoryDetails,
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId'] ?? '';
        final extra = state.extra as Map<String, dynamic>?;
        final categoryName = extra?['categoryName'] as String? ?? 'Category';
        return CategoryDetailsPage(
          categoryId: categoryId,
          categoryName: categoryName,
        );
      },
    ),
    GoRoute(
      path: RouteNames.browseServices,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return BrowseServicesPage(
          initialLocationText: extra?['locationText'] as String?,
          initialCategoryId: extra?['categoryId'] as String?,
          initialCategoryName: extra?['initialCategoryName'] as String?,
        );
      },
    ),
    GoRoute(
      path: RouteNames.blog,
      builder: (context, state) => const BlogPage(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              BlogArticlePage(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.aboutUs,
      builder: (context, state) => const AboutUsPage(),
    ),
    GoRoute(
      path: AppRoutes.referralProgram,
      builder: (context, state) => const ReferralProgramPage(),
    ),
    GoRoute(
      path: AppRoutes.becomeProvider,
      builder: (context, state) => const BecomeProviderPage(),
    ),

    // Footer pages
    GoRoute(
      path: '/contact-us',
      builder: (context, state) => const ContactUsPage(),
    ),
    GoRoute(
      path: '/help-centre',
      builder: (context, state) => const HelpCentrePage(),
    ),
    GoRoute(path: AppRoutes.faq, builder: (context, state) => const FaqPage()),
    GoRoute(
      path: '/how-it-works',
      builder: (context, state) => const HowItWorksPage(),
    ),
    GoRoute(
      path: '/trust-safety',
      builder: (context, state) => const TrustSafetyPage(),
    ),
    GoRoute(
      path: '/terms-of-service',
      builder: (context, state) => const TermsOfServicePage(),
    ),
    GoRoute(
      path: AppRoutes.insurancePolicy,
      builder: (context, state) => const InsurancePolicy(),
    ),
    GoRoute(
      path: '/privacy-policy',
      builder: (context, state) => const PrivacyPolicyPage(),
    ),
    GoRoute(
      path: '/gst-information',
      builder: (context, state) => const GstInformationPage(),
    ),

    // Auth Routes (Outside Shell)
    GoRoute(
      path: RouteNames.login,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        // initialRole: query param (router guard) takes priority over extra.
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
        // redirectTo from query params (router guard) takes priority over extra.
        final queryRedirectTo = state.uri.queryParameters['redirectTo'];
        final redirectTo =
            (queryRedirectTo != null && queryRedirectTo.isNotEmpty)
            ? queryRedirectTo
            : extra?['redirectTo'] as String?;
        final initialEmail = state.uri.queryParameters['email'];
        return PendingSnackbarListener(
          child: WebLoginPage(
            redirectTo: redirectTo,
            initialRole: initialRole,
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
        final redirectTo =
            (queryRedirectTo != null && queryRedirectTo.isNotEmpty)
            ? queryRedirectTo
            : extra?['redirectTo'] as String?;
        String? referralCode =
            state.uri.queryParameters['ref'] ??
            state.uri.queryParameters['referralCode'] ??
            Uri.base.queryParameters['ref'] ??
            Uri.base.queryParameters['referralCode'] ??
            extra?['referralCode'] as String?;
        if (referralCode == null && Uri.base.hasFragment) {
          try {
            final fragUri = Uri.parse(Uri.base.fragment);
            referralCode = fragUri.queryParameters['ref'] ??
                fragUri.queryParameters['referralCode'];
          } catch (_) {}
        }
        return WebSignupPage(
          redirectTo: redirectTo,
          initialRole: initialRole,
          referralCode: referralCode,
        );
      },
    ),
    GoRoute(
      path: RouteNames.forgotPassword,
      builder: (context, state) => const ResetPasswordPage(),
    ),
    GoRoute(
      path: AppRoutes.resetPassword,
      builder: (context, state) => const ResetPasswordPage(),
    ),
    GoRoute(
      path: '/check-email',
      builder: (context, state) {
        final email = state.extra as String? ?? '';
        return CheckEmailPage(email: email);
      },
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Map<String, dynamic>) {
          return VerifyEmailPage(
            email: extra['email'] as String? ?? '',
            redirectTo: extra['redirectTo'] as String?,
            initialRole: extra['initialRole'] as AuthRole?,
          );
        }
        return VerifyEmailPage(email: extra as String? ?? '');
      },
    ),
    GoRoute(
      path: RouteNames.publicDeletePermanentlyAccount,
      builder: (context, state) => const DeleteAccountPage(),
    ),
    GoRoute(
      path: '/auth/confirm',
      builder: (context, state) {
        // In Flutter Web with hash routing, query parameters might be before OR after the #
        // depending on exactly how Supabase or the browser formatted the redirect.
        String? tokenHash =
            state.uri.queryParameters['token_hash'] ??
            Uri.base.queryParameters['token_hash'];
        String? code =
            state.uri.queryParameters['code'] ??
            Uri.base.queryParameters['code'];
        String? type =
            state.uri.queryParameters['type'] ??
            Uri.base.queryParameters['type'];
        if (Uri.base.hasFragment) {
          try {
            final fragUri = Uri.parse(Uri.base.fragment);
            tokenHash ??= fragUri.queryParameters['token_hash'];
            code ??= fragUri.queryParameters['code'];
            type ??= fragUri.queryParameters['type'];
          } catch (_) {}
        }

        return AuthConfirmPage(tokenHash: tokenHash, code: code, type: type);
      },
    ),
    GoRoute(
      path: AppRoutes.authCallback,
      builder: (context, state) {
        String? code =
            state.uri.queryParameters['code'] ??
            Uri.base.queryParameters['code'];
        String? error =
            state.uri.queryParameters['error'] ??
            Uri.base.queryParameters['error_description'] ??
            Uri.base.queryParameters['error'];
        if (Uri.base.hasFragment) {
          try {
            final fragUri = Uri.parse(Uri.base.fragment);
            code ??= fragUri.queryParameters['code'];
            error ??=
                fragUri.queryParameters['error_description'] ??
                fragUri.queryParameters['error'];
          } catch (_) {}
        }
        return AuthCallbackPage(code: code, error: error);
      },
    ),

    // Admin Login (special URL, outside Shell)
    GoRoute(
      path: RouteNames.adminLogin,
      builder: (context, state) =>
          const PendingSnackbarListener(child: AdminLoginPage()),
    ),
    GoRoute(
      path: '/auth/reset',
      builder: (context, state) {
        // Pass the PKCE code so the page can exchange it manually if
        // Supabase.initialize() did not process it yet (race condition on web).
        String? code = state.uri.queryParameters['code'] ??
            Uri.base.queryParameters['code'];
        String? tokenHash =
            state.uri.queryParameters['token_hash'] ??
            Uri.base.queryParameters['token_hash'];
        String? type =
            state.uri.queryParameters['type'] ??
            Uri.base.queryParameters['type'];
        if (Uri.base.hasFragment) {
          try {
            final fragUri = Uri.parse(Uri.base.fragment);
            code ??= fragUri.queryParameters['code'];
            tokenHash ??= fragUri.queryParameters['token_hash'];
            type ??= fragUri.queryParameters['type'];
          } catch (_) {}
        }
        return ResetPasswordPage(
          isRecovery: true,
          recoveryCode: code,
          tokenHash: tokenHash,
          type: type,
        );
      },
    ),

    // Seeker Home (Outside Shell)
    GoRoute(
      path: RouteNames.seekerHome,
      builder: (context, state) =>
          const PendingSnackbarListener(child: SeekerHomePage()),
    ),

    // Post Task (Outside Shell)
    GoRoute(
      path: RouteNames.postTask,
      builder: (context, state) => const PostTaskPage(),
    ),

    // Provider Home (Outside Shell)
    GoRoute(
      path: RouteNames.providerHome,
      builder: (context, state) =>
          const PendingSnackbarListener(child: ProviderHomePage()),
    ),
    GoRoute(
      path: RouteNames.browseProviders,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return BrowseProvidersPage(
          initialLocationText: extra?['locationText'] as String?,
          initialCategoryId: extra?['categoryId'] as String?,
          initialCategoryName: extra?['initialCategoryName'] as String?,
        );
      },
    ),
    GoRoute(
      path: RouteNames.providerProfile,
      builder: (context, state) {
        final providerId = state.pathParameters['providerId'] ?? '';
        return ProviderProfilePage(providerId: providerId);
      },
    ),

    // Shell Route for Web Dashboard Seeker
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return PendingSnackbarListener(
          child: WebShell(role: NavBarRole.seeker, child: child),
        );
      },
      routes: [
        GoRoute(
          path: RouteNames.seekerServices,
          builder: (context, state) => const PostedTaskPage(),
        ),
        GoRoute(
          path: RouteNames.seekerServiceDetails,
          builder: (context, state) {
            final serviceId = state.pathParameters['id'];

            return ServiceDetailsPage(
              jobId: serviceId,
              isComingFromBidding: false,
            );
          },
        ),

        GoRoute(
          path: RouteNames.bidding,
          builder: (context, state) => const ActiveBiddingPage(),
        ),
        GoRoute(
          path: RouteNames.seekerBiddingDetails,
          builder: (context, state) {
            final serviceId = state.pathParameters['id'];

            return ServiceDetailsPage(
              jobId: serviceId,
              isComingFromBidding: true,
            );
          },
        ),
        GoRoute(
          path: RouteNames.seekerBookings,
          builder: (context, state) => const SeekerBookingsPage(),
        ),
        GoRoute(
          path: RouteNames.taskBidding,
          builder: (context, state) {
            final jobId = state.extra as String? ?? "";
            return BidsPage(jobId: jobId);
          },
        ),
        // 🟢 1. CUSTOMER / USER CHAT SHELL ROUTE
        GoRoute(
          path: RouteNames.chat, // E.g., '/chat'
          builder: (context, state) => const ChatShell(
            selectedConversationId: null,
            child: Center(
              child: Text('Select a conversation to view messages'),
            ),
          ),
          routes: [
            // 1. 🟢 Specific path first: Matches /chat/:messageType/:roomId (Admin threads)
            GoRoute(
              path: ':messageType/:roomId',
              builder: (context, state) {
                final roomId = state.pathParameters['roomId'];
                final messageType = state.pathParameters['messageType'];

                return ChatShell(
                  selectedConversationId: roomId,
                  messageType:
                      messageType, // 🔥 FIX: Pass messageType to ChatShell here!
                  child: ConversationView(
                    selectedConversationId: roomId,
                    messageType: messageType,
                  ),
                );
              },
            ),

            // 2. 🟢 Fallback path second: Matches /chat/:roomId
            GoRoute(
              path: ':roomId',
              builder: (context, state) {
                final roomId = state.pathParameters['roomId'];

                return ChatShell(
                  selectedConversationId: roomId,
                  messageType: null, // Keeps it clean for normal chats
                  child: ConversationView(
                    selectedConversationId: roomId,
                    messageType: null,
                  ),
                );
              },
            ),
          ],
        ),

        //
        GoRoute(
          path: RouteNames.notifications,
          builder: (context, state) => const NotificationPage(),
        ),
        GoRoute(
          path: RouteNames.seekerPayment,
          builder: (context, state) => const PaymentPage(),
        ),
        // [Added on 29 Oct 2026 - Seeker Rewards & Wallet]
        GoRoute(
          path: RouteNames.seekerWallet,
          builder: (context, state) => const SeekerWalletWebPage(),
        ),
        GoRoute(
          path: RouteNames.favorites,
          builder: (context, state) => const SeekerFavoritesPage(),
        ),
        GoRoute(
          path: RouteNames.providerFavouritesProfile,
          builder: (context, state) {
            final providerId = state.pathParameters['providerId'] ?? "";

            return ProviderProfilePage(
              providerId: providerId,
              showNavBar: false,
              showFooter: false,
            );
          },
        ),
        GoRoute(
          path: RouteNames.settings,
          builder: (context, state) =>
              const Center(child: AccountSettingPage(gotoTabIndex: 0)),
        ),
        GoRoute(
          path: RouteNames.passwordSettings,
          builder: (context, state) =>
              const Center(child: AccountSettingPage(gotoTabIndex: 1)),
        ),
        GoRoute(
          path: RouteNames.cardsSettings,
          builder: (context, state) =>
              const Center(child: AccountSettingPage(gotoTabIndex: 2)),
        ),
        GoRoute(
          path: RouteNames.notificationSettings,
          builder: (context, state) =>
              const Center(child: AccountSettingPage(gotoTabIndex: 3)),
        ),
      ],
    ),

    // Shell Route for Web Dashboard Provider
    ShellRoute(
      navigatorKey: _shellNavigatorProviderKey,
      builder: (context, state, child) {
        return PendingSnackbarListener(
          child: WebShell(role: NavBarRole.provider, child: child),
        );
      },
      routes: [
        GoRoute(
          path: RouteNames.providerSettings,
          builder: (context, state) =>
              const Center(child: ProviderAccountSettingPage(gotoTabIndex: 0)),
        ),
        GoRoute(
          path: RouteNames.providerVerificationSetting,
          builder: (context, state) =>
              const Center(child: ProviderAccountSettingPage(gotoTabIndex: 1)),
        ),
        GoRoute(
          path: RouteNames.providerCertificationSetting,
          builder: (context, state) =>
              const Center(child: ProviderAccountSettingPage(gotoTabIndex: 2)),
        ),
        GoRoute(
          path: RouteNames.providerPasswordSettingWeb,
          builder: (context, state) =>
              const Center(child: ProviderAccountSettingPage(gotoTabIndex: 3)),
        ),
        GoRoute(
          path: RouteNames.providerBankAccountSettingWeb,
          builder: (context, state) =>
              const Center(child: ProviderAccountSettingPage(gotoTabIndex: 4)),
        ),
        GoRoute(
          path: RouteNames.providerNotificationSetting,
          builder: (context, state) =>
              const Center(child: ProviderAccountSettingPage(gotoTabIndex: 5)),
        ),
        GoRoute(
          path: RouteNames.providerChat,
          builder: (context, state) => const ChatShell(
            selectedConversationId: null,
            child: Center(
              child: Text('Select a conversation to view messages'),
            ),
          ),
          routes: [
            GoRoute(
              path: ':messageType/:roomId',
              builder: (context, state) {
                final roomId = state.pathParameters['roomId'];
                final messageType = state.pathParameters['messageType'];

                return ChatShell(
                  selectedConversationId: roomId,
                  messageType: messageType,
                  child: ConversationView(
                    selectedConversationId: roomId,
                    messageType: messageType,
                  ),
                );
              },
            ),

            GoRoute(
              path: ':roomId',
              builder: (context, state) {
                final roomId = state.pathParameters['roomId'];

                return ChatShell(
                  selectedConversationId: roomId,
                  messageType: null,
                  child: ConversationView(
                    selectedConversationId: roomId,
                    messageType: null,
                  ),
                );
              },
            ),
          ],
        ),

        GoRoute(
          path: RouteNames.providerNotifications,
          builder: (context, state) => const NotificationPage(),
        ),
        GoRoute(
          path: RouteNames.providerBids,
          builder: (context, state) => const MyBidsPage(),
        ),
        GoRoute(
          path: RouteNames.providerMyServices,
          builder: (context, state) => const MyServicePage(),
        ),
        GoRoute(
          path: RouteNames.providerRefundRequest,
          builder: (context, state) => const RefundRequestView(),
        ),
        GoRoute(
          path: RouteNames.providerRefundRequestDetails,
          builder: (context, state) {
            final refundId = state.pathParameters['refundId'] ?? '';
            return RefundRequestDetails(refundId: refundId);
          },
        ),
        GoRoute(
          path: RouteNames.providerPayment,
          builder: (context, state) => const ProviderPaymentPage(),
        ),
        // [Added on 29 Oct 2026 - Provider Rewards & Bonuses]
        GoRoute(
          path: RouteNames.providerWallet,
          builder: (context, state) => const ProviderWalletWebPage(),
        ),
        GoRoute(
          path: RouteNames.providerWithdrawalWallet,
          builder: (context, state) =>
              const ProviderWithdrawalWalletWebPage(),
        ),
        GoRoute(
          path: RouteNames.providerBookings,
          builder: (context, state) => const ProviderBookingsPage(),
        ),
        GoRoute(
          path: RouteNames.providerFeed,
          builder: (context, state) => const ProviderFeedPage(),
        ),
        GoRoute(
          path: RouteNames.providerFeedDetails,
          builder: (context, state) {
            final feedId = state.pathParameters['feedId'] ?? '';
            return ProviderFeedDetailsPage(feedId: feedId);
          },
        ),
      ],
    ),
    // Stripe Redirect Handlers
    GoRoute(
      path: '/cards',
      builder: (context, state) {
        final added = state.uri.queryParameters['added'] == 'true';
        final cancelled = state.uri.queryParameters['cancelled'] == 'true';
        final sessionId = state.uri.queryParameters['session_id'];

        return AddCardReturnHandler(
          cardStatus: added ? 'added' : (cancelled ? 'cancelled' : 'unknown'),
          sessionId: sessionId,
        );
      },
    ),
    GoRoute(
      path: '/checkout/success',
      builder: (context, state) =>
          const PaymentReturnHandler(status: 'success'),
    ),
    GoRoute(
      path: '/checkout/cancel',
      builder: (context, state) => const PaymentReturnHandler(status: 'cancel'),
    ),

    ShellRoute(
      builder: (context, state, child) =>
          WebShell(role: NavBarRole.admin, child: child),
      routes: [
        GoRoute(
          path: RouteNames.adminDashboard,
          builder: (context, state) => const Center(child: AdminDashboard()),
        ),
        GoRoute(
          path: RouteNames.adminSeekers,
          builder: (context, state) => AdminSeekersPage(),
        ),
        GoRoute(
          path: RouteNames.adminProviders,
          builder: (context, state) =>
              const Center(child: AdminProvidersPage()),
        ),
        GoRoute(
          path: RouteNames.adminVerify,
          redirect: (context, state) => RouteNames.adminVerifyVerification,
        ),
        GoRoute(
          path: RouteNames.adminVerifyVerification,
          builder: (context, state) => const AdminVerificationPage(),
        ),
        GoRoute(
          path: RouteNames.adminVerifyVerificationDetails,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return AdminVerificationDetailsPage(providerId: id);
          },
        ),
        GoRoute(
          path: RouteNames.adminVerifyCertification,
          builder: (context, state) => const AdminCertificationPage(),
        ),
        GoRoute(
          path: RouteNames.adminVerifyCertificationDetails,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final providerName = state.extra as String? ?? 'Provider';
            return AdminCertificationDetailsPage(
              providerId: id,
              providerName: providerName,
            );
          },
        ),
        GoRoute(
          path: RouteNames
              .adminMessages, // Ensure this equals exactly '/admin/messages'
          builder: (context, state) => const AdminChatPage(
            selectedId: null,
            isWarningThread: false,
            child: Center(
              child: Text('Select a conversation to view messages'),
            ),
          ),
          routes: [
            GoRoute(
              path: ':messageType/:roomId',
              builder: (context, state) {
                final roomId = state.pathParameters['roomId'];
                final messageType = state.pathParameters['messageType'];
                final isWarning = messageType == 'warning-threads';

                return AdminChatPage(
                  selectedId: roomId,
                  isWarningThread: isWarning,
                  child: AdminConversationView(
                    selectedId: roomId,
                    isWarningThread: isWarning,
                    // 🟢 Cleaned up! recipientName, recipientProfileURL, and isClosed removed.
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: RouteNames.adminPayments,
          builder: (context, state) => AdminPayments(),
        ),
        GoRoute(
          path: RouteNames.adminCategories,
          builder: (context, state) => const AdminCategoriesPage(),
        ),
        GoRoute(
          path: RouteNames.adminBlogs,
          builder: (context, state) => const AdminBlogPage(),
        ),
        GoRoute(
          path: RouteNames.adminReports,
          builder: (context, state) => ReportPage(),
        ),
        // [Admin Referral Program]
        GoRoute(
          path: RouteNames.adminReferral,
          redirect: (context, state) => RouteNames.adminReferralOverview,
        ),
        GoRoute(
          path: RouteNames.adminReferralOverview,
          builder: (context, state) => const AdminReferralOverviewPage(),
        ),
        GoRoute(
          path: RouteNames.adminReferralsList,
          builder: (context, state) => const AdminReferralsListPage(),
        ),
        GoRoute(
          path: RouteNames.adminReferralRewards,
          builder: (context, state) => const AdminReferralRewardsPage(),
        ),
        GoRoute(
          path: RouteNames.adminReferralFraudFlags,
          builder: (context, state) => const AdminReferralFraudFlagsPage(),
        ),
        GoRoute(
          path: RouteNames.adminReferralSettings,
          builder: (context, state) => const AdminReferralSettingsPage(),
        ),
        // [Admin Rewards Route - redirects to rewards page]
        GoRoute(
          path: RouteNames.adminRewards,
          redirect: (context, state) => RouteNames.adminReferralRewards,
        ),
        GoRoute(
          path: RouteNames.adminSetting,
          builder: (context, state) => AdminSettingPage(),
        ),
        GoRoute(
          path: RouteNames.adminNotification,
          builder: (context, state) => NotificationPage(),
        ),
        GoRoute(
          path: RouteNames.adminBidNotification,
          builder: (context, state) => AdminBidNotificationPage(),
        ),
      ],
    ),
  ],
);
