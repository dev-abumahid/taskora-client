/// User-facing auth and routing snackbar messages.
class AuthMessages {
  AuthMessages._();

  static const String logoutSuccess = 'You have been logged out successfully.';

  /// Shown on the login page when the selected tab does not match the account.
  static String loginWrongRoleSelected(String registeredRole) =>
      'You selected a different role. This account is registered as a '
      '$registeredRole. Please select $registeredRole and try again.';

  /// Shown when a provider tries to open a seeker-only route (auth guard).
  static const String providerOnSeekerRoute =
      'This area is for Seeker accounts only. '
      'You have been redirected to the Provider home.';

  /// Shown when a seeker tries to open a provider-only route (auth guard).
  static const String seekerOnProviderRoute =
      'This area is for Provider accounts only. '
      'You have been redirected to the Seeker home.';
}
