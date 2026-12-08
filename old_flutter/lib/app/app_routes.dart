/// Named route paths — use these constants everywhere to avoid magic strings.
abstract class AppRoutes {
  static const home = '/';
  static const categories = '/categories';
  static const browseServices = '/browse-services';
  static const howItWorks = '/how-it-works';
  static const blog = '/blog';
  static const aboutUs = '/about-us';
  static const referralProgram = '/referral-program';
  static const becomeProvider = '/become-provider';
  // Support
  static const helpCentre = '/help-centre';
  static const faq = '/faq';
  static const contactUs = '/contact-us';
  // Legal
  static const termsOfService = '/terms-of-service';
  static const privacyPolicy = '/privacy-policy';
  static const gstInformation = '/gst-information';
  static const trustSafety = '/trust-safety';
  static const insurancePolicy = '/insurance-protection';
  // Seeker
  static const seekerHome = '/seeker/home';
  static const postTask = '/seeker/post-task';

  // Provider
  static const providerHome = '/provider';

  // Auth
  static const login = '/login';
  static const signup = '/signup';
  static const resetPassword = '/reset-password';
  static const checkEmail = '/check-email';
  static const verifyEmail = '/verify-email';
  static const authConfirm = '/auth/confirm';
  static const authCallback = '/auth/callback';
  static const authReset = '/auth/reset';
}
