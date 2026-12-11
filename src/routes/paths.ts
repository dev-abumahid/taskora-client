/** Public-site paths, ported from old_flutter/lib/app/app_routes.dart. */
export const PATHS = {
  home: "/",
  categories: "/categories",
  categoryDetails: (categoryId: string) => `/categories/${categoryId}`,
  browseServices: "/browse-services",
  howItWorks: "/how-it-works",
  referralProgram: "/referral-program",
  becomeProvider: "/become-provider",
  postTask: "/seeker/post-task",
  taskPreview: (taskId: string) => `/seeker/task/${taskId}`,
  providerFeed: "/dashboard/provider/feed",
  providerFeedDetails: (jobId: string) => `/dashboard/provider/feed/${jobId}`,
  login: "/login",
  signup: "/signup",
  forgotPassword: "/forgot-password",
  /** Where the password reset email link lands (Flutter authReset). */
  resetPassword: "/auth/reset",
  /** Where Supabase sends the browser back after Google sign-in. */
  authCallback: "/auth/callback",
  providerHome: "/dashboard/provider",
  providerChat: "/dashboard/provider/message",
  providerReferrals: "/dashboard/provider/referral",
  seekerWallet: "/dashboard/seeker/reward",
  seekerWalletTransactions: "/dashboard/seeker/reward/transactions",
  providerWalletTransactions: "/dashboard/provider/referral/transactions",
  /** Notifications page of any dashboard role. */
  roleNotifications: (role: string) => `/dashboard/${role}/notification`,
  /** Messages page of any dashboard role, optionally one conversation. */
  roleMessages: (role: string, conversationId?: string) =>
    `/dashboard/${role}/message${conversationId ? `/${conversationId}` : ""}`,
  /** A conversation: direct ones at chat/:id, admin threads under a segment. */
  providerChatRoom: (segment: string | null, id: string) =>
    `/dashboard/provider/message/${segment ? `${segment}/` : ""}${id}`,
  providerBookingDetails: (bookingId: string) =>
    `/dashboard/provider/booking/${bookingId}`,
  seekerHome: "/dashboard/seeker",
  seekerRequestedServices: "/dashboard/seeker/requested-service",
  /** A requested service's details (seekerServiceDetails in Flutter). */
  seekerServiceDetails: (jobId: string) =>
    `/dashboard/seeker/requested-service/${jobId}`,
  seekerActiveBidding: "/dashboard/seeker/active-bidding",
  /** A bidding service's details (seekerBiddingDetails in Flutter). */
  seekerBiddingDetails: (jobId: string) =>
    `/dashboard/seeker/active-bidding/${jobId}`,
  /** Bids received on a task (taskBidding in Flutter). */
  seekerTaskBids: (jobId: string) =>
    `/dashboard/seeker/active-bidding/${jobId}/bids`,
  seekerFavorites: "/dashboard/seeker/favorite",
  /** A favourite provider's profile (providerFavouritesProfile in Flutter). */
  seekerFavoriteProvider: (providerId: string) =>
    `/dashboard/seeker/favorite/providers/${providerId}`,
  seekerSettings: "/dashboard/seeker/setting",
  seekerSettingsCards: "/dashboard/seeker/setting?tab=cards",
  adminHome: "/dashboard/admin",
  adminSeekers: "/dashboard/admin/seekers",
  adminProviders: "/dashboard/admin/providers",
  adminVerification: "/dashboard/admin/verification",
  adminVerificationDetails: (providerId: string) =>
    `/dashboard/admin/verification/${providerId}`,
  adminMessages: "/dashboard/admin/messages",
  adminCertification: "/dashboard/admin/certification",
  adminCertificationDetails: (providerId: string) =>
    `/dashboard/admin/certification/${providerId}`,
  blog: "/blog",
  blogArticle: (articleId: string) => `/blog/${articleId}`,
  aboutUs: "/about-us",
  helpCentre: "/help-centre",
  faq: "/faq",
  contactUs: "/contact-us",
  trustSafety: "/trust-safety",
  termsOfService: "/terms-of-service",
  privacyPolicy: "/privacy-policy",
  gstInformation: "/gst-information",
  insurancePolicy: "/insurance-protection",
} as const;
