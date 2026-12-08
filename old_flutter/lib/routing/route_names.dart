class RouteNames {
  RouteNames._();

  // Auth & Landing
  static const String landing = '/';
  static const String categories = '/categories';
  static const String categoryDetails = '/categories/:categoryId';
  static const String browseServices = '/browse-services';
  static const String login = '/login';
  static const String register = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const howItWorks = '/how-it-works';
  static const String blog = '/blog';
  static String blogArticle(String id) => '$blog/${Uri.encodeComponent(id)}';
  static const String aboutUs = '/about-us';
  static const String referralProgram = '/referral-program';
  static const deleteAccount = '/me/delete-account';
  static const String publicDeletePermanentlyAccount =
      '/permanently-delete-account';

  // Seeker
  static const String seekerHome = '/seeker';
  static const String seekerActiveBidding = '/active-bidding';
  static const String postTask = '/seeker/post-task';
  static const String seekerCategories = '/seeker/categories';
  static const String browseProviders = '/browse-providers';
  static const String providerProfile = '/browse-providers/:providerId';
  static String seekerServiceDetails = '/seeker/services/:id';
  static String seekerBiddingDetails = '/seeker/bidding/:id';
  static String editServiceDetails = '/edit-service-details';
  static String cancelSubscription = '/cancel-subscription';
  static String serviceReview = '/service-review/:providerName/:serviceName';

  // static const String browseProviders = '/seeker/providers';
  // static const String providerProfile = '/seeker/providers/:providerId';

  static const String providerFavouritesProfile =
      '/seeker/favorites/providers/:providerId';
  static const String seekerServices = '/seeker/services';
  static const String taskPreview = '/seeker/tasks/:taskId';
  static const String taskBidding = '/seeker/bidding/:taskId/bids';
  static const String bidding = '/seeker/bidding';
  static String serviceBidding(String id) => '/seeker/bidding/$id/bids';
  static const String favorites = '/seeker/favorites';
  static const String completedTasks = '/seeker/completed';
  static const String seekerPayment = '/seeker/payment';
  static const String seekerBookings = '/seeker/bookings';
  // [Added on 29 Oct 2026 - Seeker Rewards & Wallet]
  static const String seekerWallet = '/seeker/wallet';

  // Provider
  static const String providerHome = '/provider-home';
  static const String providerJobDetails = '/job-details/:jobId';
  static const String providerBids = '/provider/bids';
  static const String providerBidsDetails = '/bid-details/:jobId';
  static const String providerProfile2 = '/provider/profile';
  static const String providerEarnings = '/provider/earnings';
  static const String providerMyServices = '/provider/tasks';
  static const String providerServiceDetails = '/service-details/:serviceId';

  static const String providerFeed = '/provider/feed';
  static const String providerFeedDetails = '/provider/feed/:feedId';
  static const String providerViewProfile = '/provider/providers/:providerId';

  // Provider Verification
  static const String providerVerification = '/provider-verification';
  static const String providerBusinessVerify = '/business-details';
  static const String providerIdentityVerify = '/identity';
  static const String providerSelfieVerify = '/selfie';
  static const String providerWorkVerify = '/work-check';
  static const String providerPoliceVerify = '/police-check';

  // Provider Payments
  static const String providerPayment = '/provider/payment';
  static const String providerPaymentDetails = '/payment-details/:jobId';
  // [Added on 29 Oct 2026 - Provider Rewards & Bonuses]
  static const String providerWallet = '/provider/wallet';
  static const String providerWithdrawalWallet = '/provider/wallet/withdrawals';

  // Provider Refunds
  static const String providerRefundRequest = '/provider/refund-request';
  static const String providerRefundRequestDetails =
      '/provider/refund-request/:refundId';
  static const String providerRefundRequestReject = '/reject/:refundId';

  // Provider Bookings
  static const String providerBookings = '/provider/bookings';
  static const String providerBookingDetails = '/booking-details/:bookingId';

  // Admin
  static const String adminLogin = '/admin/login';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminSeekers = '/admin/seekers';
  static const String adminProviders = '/admin/providers';
  static const String adminVerify = '/admin/verify';
  static const String adminVerifyVerification = '/admin/verify/verification';
  static const String adminVerifyVerificationDetails =
      '/admin/verify/verification/:id';
  static const String adminVerifyCertification = '/admin/verify/certification';
  static const String adminVerifyCertificationDetails =
      '/admin/verify/certification/:id';
  static const String adminMessages = '/admin/messages';
  static const String adminPayments = '/admin/payments';
  static const String adminCategories = '/admin/categories';
  static const String adminBlogs = '/admin/blogs';
  static const String adminReports = '/admin/reports';
  static const String adminSetting = '/admin/setting';
  static const String adminNotification = '/admin/notification';
  static const String adminBidNotification = '/admin/notification/bids';

  static const String adminUsers = '/admin/users';
  static const String adminTasks = '/admin/tasks';
  // [Admin Referral Program]
  static const String adminReferral = '/admin/referral';
  static const String adminReferralOverview = '/admin/referral/overview';
  static const String adminReferralsList = '/admin/referral/list';
  static const String adminReferralRewards = '/admin/referral/rewards';
  static const String adminReferralFraudFlags = '/admin/referral/fraud-flags';
  static const String adminReferralSettings = '/admin/referral/settings';
  // [Redirects to adminReferralRewards]
  static const String adminRewards = '/admin/rewards';

  // Shared
  static const String chat = '/chat';
  static const String chatRoom = '$chat/:roomId';

  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String passwordSettings = '/settings/password';
  static const String cardsSettings = '/settings/cards';
  static const String notificationSettings = '/settings/notifications';
  static const String helpAndSupport = '/help-and-support';
  static const String safety = '/safety';

  static const String providerSettings = '/provider/settings';
  static const String providerVerificationSetting = '/provider/verification';
  static const String providerCertificationSetting = '/provider/certification';
  static const String providerPasswordSettingWeb = '/provider/password';
  static const String providerBankAccountSettingWeb = '/provider/bank-account';
  static const String providerNotificationSetting = '/provider/notification';

  static const String providerProfileEdit = '/profile-edit';
  static const String providerCertification = '/certification';
  static const String providerPasswordSetting = '/password-setting';
  static const String providerBankDetails = '/bank-details';
  static const String providerNotificationSettings = '/notification-settings';
  static const String providerNotifications = '/provider/notifications';

  static const String providerChat = '/provider/chat';
  static const String seekerChat = '/seeker/chat';
  static const String chatGeneralConversation =
      '/general-conversation/:conversationId';
  static const String chatSupportConversation =
      '/support-conversation/:ticketId';
  static const String chatWarningConversation =
      '/warning-conversation/:threadId';
  static const String providerChatRoom = '$providerChat/:roomId';
}
