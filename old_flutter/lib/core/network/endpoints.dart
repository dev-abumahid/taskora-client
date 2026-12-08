class AppEndpoints {
  AppEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';

  // Categories
  static const String categories = '/categories';
  static const String categoriesNames = '/categories';
  static const String categoryById = '/categories/{id}';
  static const String categoryAssets = '/categories/{id}';

  // Public
  static const String blogs = '/blogs';
  static const String contactUs = '/contact';

  // Providers
  static const String providersBrowse = '/providers/browse';

  // Seeker
  static const String jobsExplore = '/jobs/explore';
  static const String jobs = '/jobs';
  static const String postTask = '/tasks';
  static const String tasks = '/tasks';
  static const String taskById = '/tasks/{id}';
  static const String taskBids = '/tasks/{id}/bids';
  static const String providers = '/providers';
  static const String providerById = '/providers/{id}';
  static const String favorites = '/seeker/favorites';

  // Provider
  static const String providerDashboard = '/provider/dashboard';
  static const String providerFeedJobs = '/jobs/feed';
  static const String providerBids = '/provider/bids';
  static const String earnings = '/provider/earnings';
  static const String providerPaymentSummary = '/payments/provider/summary';
  static const String providerPaymentList = '/payments/provider/list';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminDashboardSummary = '$adminDashboard/summary';
  static const String adminRevenueChart = '$adminDashboard/charts/revenue';
  static const String adminJobChart = '$adminDashboard/charts/jobs';
  static const String adminAuditLog = '/admin/audit-logs';
  static const String adminUsers = '/admin/users';
  static const String adminTasks = '/admin/tasks';
  static const String adminSeekers = '/admin/seekers';
  static const String adminProviders = '/admin/providers';
  static const String adminPaymentSummary = '/admin/payments/summary';
  static const String adminPayments = '/admin/payments';
  static const String adminReports = '/admin/reports';
  static const String adminVerificationSubmissions =
      '/admin/providers/verification-submissions';
  static const String adminVerificationDetails =
      '/admin/providers/{id}/verification';
  static const String adminVerificationStep =
      '/admin/providers/verification/steps/{stepId}';
  static const String adminCertifications = '/admin/certifications';
  static const String adminCertificationDetails = '/admin/certifications/{id}';
  static const String adminProviderCertifications =
      '/admin/providers/{id}/certifications';

  // Admin Referrals
  static const String adminReferralSettings =
      '/admin/referrals/settings/{program}';
  static const String adminReferralSettingsAll = '/admin/referrals/settings';
  static const String adminReferralSettingsHistory =
      '/admin/referrals/settings-history';
  static const String adminReferralOverview = '/admin/referrals/overview';
  static const String adminReferralReports = '/admin/referrals/reports';
  static const String adminReferralRevenueReport =
      '/admin/referrals/revenue-report';
  static const String adminReferralRewards = '/admin/referrals/rewards';
  static const String adminReferralRewardById =
      '/admin/referrals/rewards/{id}';
  static const String adminReferralRewardHold =
      '/admin/referrals/rewards/{id}/hold';
  static const String adminReferralRewardApprove =
      '/admin/referrals/rewards/{id}/approve';
  static const String adminReferralRewardReject =
      '/admin/referrals/rewards/{id}/reject';
  static const String adminReferralFraudFlags = '/admin/referrals/fraud-flags';
  static const String adminReferralFraudFlagReview =
      '/admin/referrals/fraud-flags/{id}/review';
  static const String adminReferrals = '/admin/referrals';
  static const String adminReferralById = '/admin/referrals/{id}';
  static const String adminWalletAdjustments =
      '/admin/wallets/{userId}/adjustments';

  // Users
  static const String usersSync = '/users/sync';
  static const String syncUser = usersSync;
  static const String usersMe = '/users/me';
  static const String meProfile = '/me/profile';
  static const String profileCompleteness = '/me/profile-completeness';
  static const String stripeOnboard = '/me/stripe/onboard';
  static const String stripeStatus = '/me/stripe/status';

  // Referral
  static const String publicReferralPrograms = '/referrals/programs';
  static const String validateReferralCode = '/referrals/validate/{code}';
  static const String referralMe = '/referrals/me';
  static const String referralInvite = '/referrals/invite';
  static const String referralReferredUsers = '/referrals/me/referred-users';
  static const String referralMeProgress = '/referrals/me/progress';
  static const String walletSummary = '/wallet/summary';
  static const String walletRewards = '/wallet/rewards';
  static const String walletTransactions = '/wallet/transactions';
  static const String walletCashbackQuote = '/wallet/cashback/quote';
  static const String walletCashbackRedemptions = '/wallet/cashback/redemptions';
  static const String walletWithdrawals = '/wallet/withdrawals';

  // Billing (Seeker only)
  static const String billingCustomer = '/billing/customer';

  // Storage (Common – all roles)
  static const String storageUploadUrl = '/storage/upload-url';
  static const String storageReadUrl = '/storage/read-url';

  // Shared
  static const String chatRooms = '/chat/rooms';
  static const String chatMessages = '/chat/rooms/{roomId}/messages';
  static const String adminSupportTickets = '/admin/support-tickets';
  static const String supportTickets = '/support-tickets';
  static const String submitSupportTicket = '/support-tickets';
  static const String adminWarningThreads = '/admin/warning-threads';
  static const String warningThreads = '/warning-threads';
  static const String supportTicketswithID = '/support-tickets/{id}';
  static const String warningThreadswithID = '/warning-threads/{id}';
  static const String adminSupportTicketsMessages =
      '/admin/support-tickets/{id}/messages';
  static const String supportTicketsMessages = '/support-tickets/{id}/messages';
  static const String adminWarningThreadsMessages =
      '/admin/warning-threads/{id}/messages';
  static const String warningThreadsMessages = '/warning-threads/{id}/messages';
  static const String adminSupportTicketsExport =
      '/admin/support-tickets/{id}/export.pdf';
  static const String adminWarningThreadsExport =
      '/admin/warning-threads/{id}/export.pdf';
  static const String adminWarningThreadsClose =
      '/admin/warning-threads/{id}/close';
  static const String supportTicketsCounts = '/support-tickets/unread-count';
  static const String warningThreadsCounts = '/warning-threads/unread-count';
  static const String messageCounts = '/conversations/unread-count';
  static const String warningThreadsRead =
      '/warning-threads/{id}/messages/read';
  static const String supportTicketsRead =
      '/support-tickets/{id}/messages/read';

  // static const String conversations = '/conversations';
  // static const String notifications = '/notifications';
  static const String payment = '/payments';

  // Conversations
  static const String conversations = '/conversations';
  static const String conversationswithID = '/conversations/{id}';
  static const String conversationMessages = '/conversations/{id}/messages';
  static const String conversationMessagesRead = '/conversations/{id}/read';
  static const String conversationsUnreadCount = '/conversations/unread-count';

  // Notifications
  static const String notifications = '/notifications';
  static const String adminBidNotifications = '/admin/notifications/bids';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationFcmToken = '/notifications/fcm-token';
  static String removeFcm(String token) => '/notifications/fcm-token/$token';
  static const String notificationFcmTokenDelete =
      '/notifications/fcm-token/{token}';
  static const String notificationRead = '/notifications/{id}/read';
  static const String notificationsReadAll = '/notifications/read-all';

  // seeker-bids
  static const String acceptJobContract = '/jobs/{id}/contract';
  static const String selectBid = '/jobs/{jobId}/select';
  static const String getBidsList = '/jobs/{id}/bids';

  // seeker-provider
  static const String bookProvider = '/bookings';
  static const String seekerBookingsList = '/bookings/my';
  static const String seekerBookingById = '/bookings/my/{id}';

  // provider-bookings
  static const String providerBookingsList = '/bookings/my';
  static const String providerBookingById = '/bookings/my/{id}';
  static const String providerBookingUpdateStatus = '/bookings/{id}/status';

  // provider-feed
  static const String jobsFeed = '/jobs/feed';
  static const String submitBid = '/jobs/{id}/bids';
  static const String updateBid = '/bids/{id}';
  static const String declineBid = '/bids/{id}/decline';

  // seeker-jobs
  static const String jobDetail = '/jobs/{id}';
  static const String myRequestsServices = '/jobs/my-requests';
  static const String myRequestsServicesCount = '/jobs/my-requests/counts';
  static const String myPaymentServices = '/jobs/my-request-payments';
  static const String myPaymentServicesCount =
      '/jobs/my-request-payments/counts';
  static const String cancelSubscriptionService = '/subscriptions/{id}/cancel';
  static const String leaveJobReview = '/reviews';
  static const String providerReviews = '/reviews/provider/{providerId}';
  static const String platformTestimonials = '/reviews/testimonials';
  static const String requestRefund = '/jobs/refund-request';

  // seeker-favourite
  static const String seekerFavourite = '/providers/favourites';
  static const String addProviderFavourite = '/providers/{id}/favourite';
  static String addFavoriteProvider(String id) => '/providers/$id/favourite';

  // seeker-account-setting
  static const String seekerDeleteCard = '/payments/cards/{id}';
  static const String seekerMyCards = '/payments/cards';
  static const String seekerMyCardsAdd = '/payments/cards/add';
  static const String myProfile = '/me';
  static const String myCreateProfile = '/me/profile';
  static const String myProfilePatch = '/me/profile';
  static const String myNotificationSettings =
      '/users/me/notification-settings';
  static const String cancelServicePreview = '/jobs/{id}/cancel-preview';
  static const String cancelService = '/jobs/{id}/cancel';
  static const String seekerSetDefaultCard = '/payments/cards/{id}/default';
  static const String reportableUsers = '/reports/reportable-users';
  static const String report = '/reports';

  // Skills (Category-scoped)
  static const String categoryAllSkills = '/categories/all-skills/{categoryId}';
  static const String categoryAddSkill = '/categories/add-skill/{categoryId}';
  static const String categoryUpdateSkill = '/categories/update-skill/{skillId}';
  static const String categoryDeleteSkill = '/categories/delete-skill/{skillId}';

  // provider-account-setting
  static const String providerBankDetails = '/me/bank-details';
  static const String providerCertification = '/me/certifications';
  static const String providerMyServices = '/jobs/my-services';
  static const String providerProfessionalDetails = '/me/professional-details';
  static const String providerWorkInfo = '/me/work-info';
  static const String providerEmployees = '/me/employees';
  static const String providerEmployeeById = '/me/employees/{id}';
  static const String providerMyBids = '/bids/my';
  static const String providerMyBidsCount = '/bids/my/counts';
  static const String providermyServicesCount = '/jobs/my-services/counts';
  static const String providerContractPayment = '/payments/{jobId}/checkout';
  static const String providerUpdateJobStatus = '/jobs/{id}/status';
  static String checkout(String serviceId) => '/payments/$serviceId/checkout';

  static const String getStates = '/locations/states';
  static const String getSuburbs = '/locations/suburbs';

  static const String verifyOTP = '/me/phone/verify-otp';
  static const String sendOTP = '/me/phone/send-otp';

  // provider-verification
  static const String verificationCase = '/verification-docs/case';
  static const String verificationStepBusiness =
      '/verification-docs/case/steps/business';
  static const String verificationStepIdentity =
      '/verification-docs/case/steps/identity';
  static const String verificationSelfieSession =
      '/verification-docs/case/selfie/session';
  static const String verificationStepSelfie =
      '/verification-docs/case/steps/selfie';
  static const String verificationStepRightToWork =
      '/verification-docs/case/steps/right-to-work';
  static const String verificationStepPoliceCheck =
      '/verification-docs/case/steps/police-check';
  static const String verificationStepFile =
      '/verification-docs/case/steps/{stepType}/files';
  static const String providerRefundRequests = '/jobs/refund-requests';
  static const String providerRefundRequestsReject =
      '/jobs/refund-requests/{id}/reject';
  static const String providerProcessRefundRequests =
      '/payments/{paymentId}/refund';
}
