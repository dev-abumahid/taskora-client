class ProfileCompletenessState {
  final bool hasChecked;
  final bool isProfileComplete;
  final bool isProfileStepDone;
  final bool isPhoneVerified;
  final bool isDismissed;
  final String? errorMessage;

  const ProfileCompletenessState({
    this.hasChecked = false,
    this.isProfileComplete = false,
    this.isProfileStepDone = false,
    this.isPhoneVerified = true,
    this.isDismissed = false,
    this.errorMessage,
  });

  bool get shouldShowCard => hasChecked && !isProfileComplete && !isDismissed;

  ProfileCompletenessState copyWith({
    bool? hasChecked,
    bool? isProfileComplete,
    bool? isProfileStepDone,
    bool? isPhoneVerified,
    bool? isDismissed,
    String? errorMessage,
  }) {
    return ProfileCompletenessState(
      hasChecked: hasChecked ?? this.hasChecked,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      isProfileStepDone: isProfileStepDone ?? this.isProfileStepDone,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isDismissed: isDismissed ?? this.isDismissed,
      errorMessage: errorMessage,
    );
  }
}
