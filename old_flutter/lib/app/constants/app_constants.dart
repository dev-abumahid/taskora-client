import 'package:flutter/foundation.dart';
import 'package:service_marketplace_au_frontend/core/config/app_env.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/side_bar.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Taskora';
  static String get baseUrl => AppEnv.baseUrl;
  static String get socketIoBaseUrl => AppEnv.socketIoBaseUrl;

  // Company Branding
  static const String companyName = 'TASKORA';
  static const String companyAbn = '14 696 072 189';
  // To use a custom logo image, set this to the asset path (e.g., 'assets/images/logo.png')
  static const String companyLogoPath = 'assets/logos/taskora_logo_blue.png';
  // To use a custom icon asset, set this to the SVG/PNG path (e.g., 'assets/icons/app_icon.svg')
  // When empty, a built-in Material icon is used alongside the company name.
  static const String companyIconPath = '';

  // Shared Preferences Keys
  static const String kAccessToken = 'access_token';
  static const String kRefreshToken = 'refresh_token';
  static const String kUserRole = 'user_role';
  static const String kUserId = 'user_id';
  static const String kFcmToken = 'fcm_token';
  // User Roles
  static const String roleSeeker = 'seeker';
  static const String roleProvider = 'provider';
  static const String roleAdmin = 'admin';

  // Pagination
  static const int defaultLimitSize = 30;

  // user legal age
  static const int defaultLegalAgeYear = 18;

  // Layout Breakpoints
  static const double tabletBreakpoint = 912.0;
  static const double phoneBreakpoint = 512.0;

  // Layout Breakpoints
  static const double minDefaultPrice = kReleaseMode ? 30 : 2;
  static const double maxDefaultPrice = 3000.0;

  static const List<SidebarItem> seekerSidebarItems = [
    SidebarItem(
      'Requested Services',
      "assets/icons/services_icon.svg",
      RouteNames.seekerServices,
    ),
    SidebarItem(
      'Active Biddings',
      "assets/icons/bidding_icon.svg",
      RouteNames.bidding,
    ),
    SidebarItem(
      'My Bookings',
      "assets/icons/services_icon.svg",
      RouteNames.seekerBookings,
    ),
    SidebarItem('Messages', "assets/icons/messages_icon.svg", RouteNames.chat),
    SidebarItem(
      'Notifications',
      "assets/icons/notification_icon.svg",
      RouteNames.notifications,
    ),
    SidebarItem(
      'Payments',
      "assets/icons/payment_icon.svg",
      RouteNames.seekerPayment,
    ),
    // [Added on 29 Oct 2026 - Seeker Rewards & Wallet]
    SidebarItem(
      'Rewards & Wallet',
      "assets/icons/payment_icon.svg",
      RouteNames.seekerWallet,
    ),
    SidebarItem(
      'Favourite',
      "assets/icons/favourite_icon.svg",
      RouteNames.favorites,
    ),
    SidebarItem(
      'Account Setting',
      "assets/icons/setting_icon.svg",
      RouteNames.settings,
    ),
  ];

  static const providerSidebarItems = [
    SidebarItem('Feed', "assets/icons/feed_icon.svg", RouteNames.providerFeed),
    SidebarItem(
      'My Bids',
      "assets/icons/bidding_icon.svg",
      RouteNames.providerBids,
    ),
    SidebarItem(
      'Bookings',
      "assets/icons/booking_icon.svg",
      RouteNames.providerBookings,
    ),
    SidebarItem(
      'My Services',
      "assets/icons/my_services_icon.svg",
      RouteNames.providerMyServices,
    ),
    SidebarItem(
      'Refund Requests',
      "assets/icons/refund_request_icon.svg",
      RouteNames.providerRefundRequest,
    ),
    SidebarItem(
      'Messages',
      "assets/icons/messages_icon.svg",
      RouteNames.providerChat,
    ),
    SidebarItem(
      'Notifications',
      "assets/icons/notification_icon.svg",
      RouteNames.providerNotifications,
    ),
    SidebarItem(
      'Payments',
      "assets/icons/payment_icon.svg",
      RouteNames.providerPayment,
    ),
    // [Added on 29 Oct 2026 - Provider Rewards & Bonuses]
    SidebarItem(
      'Referral Program',
      "assets/icons/payment_icon.svg",
      RouteNames.providerWallet,
      subItems: [
        SidebarItem(
          'Rewards & Referrals',
          "assets/icons/payment_icon.svg",
          RouteNames.providerWallet,
        ),
        SidebarItem(
          'Wallet',
          "assets/icons/payment_icon.svg",
          RouteNames.providerWithdrawalWallet,
        ),
      ],
    ),
    SidebarItem(
      'Account Setting',
      "assets/icons/setting_icon.svg",
      RouteNames.providerSettings,
    ),
  ];

  static const adminSidebarItems = [
    SidebarItem(
      'Dashboard',
      "assets/icons/dashboard_icon.svg",
      RouteNames.adminDashboard,
    ),
    SidebarItem(
      'Seekers',
      "assets/icons/seekers_icon.svg",
      RouteNames.adminSeekers,
    ),
    SidebarItem(
      'Providers',
      "assets/icons/my_services_icon.svg",
      RouteNames.adminProviders,
    ),
    SidebarItem(
      'Verify',
      "assets/icons/verification_icon.svg",
      RouteNames.adminVerify,
      subItems: [
        SidebarItem(
          'Verification',
          "assets/icons/verification_icon.svg",
          RouteNames.adminVerifyVerification,
        ),
        SidebarItem(
          'Certification',
          "assets/icons/certification_icon.svg",
          RouteNames.adminVerifyCertification,
        ),
      ],
    ),
    SidebarItem(
      'Messages',
      "assets/icons/messages_icon.svg",
      RouteNames.adminMessages,
    ),
    SidebarItem(
      'Payments',
      "assets/icons/payment_icon.svg",
      RouteNames.adminPayments,
    ),
    SidebarItem(
      'Categories',
      "assets/icons/services_icon.svg",
      RouteNames.adminCategories,
    ),
    SidebarItem('Blogs', 'assets/icons/social/blog.svg', RouteNames.adminBlogs),
    SidebarItem(
      'Reports',
      "assets/icons/reports_icon.svg",
      RouteNames.adminReports,
    ),
    // [Admin Referral Program]
    SidebarItem(
      'Referral Program',
      "assets/icons/referral.svg",
      RouteNames.adminReferral,
      subItems: [
        SidebarItem(
          'Overview',
          "assets/icons/dashboard_icon.svg",
          RouteNames.adminReferralOverview,
        ),
        SidebarItem(
          'Referrals',
          "assets/icons/referral.svg",
          RouteNames.adminReferralsList,
        ),
        SidebarItem(
          'Rewards',
          "assets/icons/reward.svg",
          RouteNames.adminReferralRewards,
        ),
        SidebarItem(
          'Fraud Flags',
          "assets/icons/fraud.svg",
          RouteNames.adminReferralFraudFlags,
        ),
        SidebarItem(
          'Settings',
          "assets/icons/setting_icon.svg",
          RouteNames.adminReferralSettings,
        ),
      ],
    ),
    SidebarItem(
      'Setting',
      "assets/icons/setting_icon.svg",
      RouteNames.adminSetting,
    ),
  ];

  static const guestSidebarItems = [
    SidebarItem(
      'Explore Services',
      "assets/icons/dashboard_icon.svg",
      RouteNames.browseServices,
    ),
    SidebarItem(
      'Request a Service',
      "assets/icons/ros_icon.svg",
      RouteNames.postTask,
    ),
    SidebarItem(
      'How it Works',
      "assets/icons/services_icon.svg",
      RouteNames.howItWorks,
    ),
    SidebarItem('Blog', "assets/icons/social/blog.svg", RouteNames.blog),
  ];

  static const allowedImageExtensions = [
    'jpg',
    'png',
    'gif',
    'jpeg',
    'webp',
    'bmp',
  ];
}
