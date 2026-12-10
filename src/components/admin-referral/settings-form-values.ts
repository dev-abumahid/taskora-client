import type {
  T_referral_settings,
  T_referral_settings_update,
} from "@/types/admin-referral";

/** Toggles as booleans; amounts and counts as typed. */
export type SettingsFormValues = {
  enabled: boolean;
  registrationReward: string;
  referralReward: string;
  minimumTaskAmount: string;
  unlimitedReferrals: boolean;
  maxSuccessfulReferrals: string;
  holdingPeriodDays: string;
  velocityLimit24h: string;
  cashbackUsagePercent: string;
  withdrawalEnabled: boolean;
  minimumWithdrawalAmount: string;
};

const whole = (value: number) => value.toFixed(0);

/** Form values of saved settings, shown like the Flutter form. */
export function toSettingsFormValues(
  settings: T_referral_settings,
): SettingsFormValues {
  return {
    enabled: settings.enabled,
    registrationReward: whole(settings.registrationReward),
    referralReward: whole(settings.referralReward),
    minimumTaskAmount: whole(settings.minimumTaskAmount),
    unlimitedReferrals: settings.unlimitedReferrals,
    maxSuccessfulReferrals: settings.maxSuccessfulReferrals?.toString() ?? "",
    holdingPeriodDays: String(settings.holdingPeriodDays),
    velocityLimit24h: String(settings.velocityLimit24h),
    cashbackUsagePercent: whole(settings.cashbackUsagePercent ?? 50),
    withdrawalEnabled: settings.withdrawalEnabled,
    minimumWithdrawalAmount: whole(settings.minimumWithdrawalAmount),
  };
}

const parse = (value: string, fallback: number) => {
  const parsed = Number(value.trim());
  return value.trim() !== "" && Number.isFinite(parsed) ? parsed : fallback;
};

/**
 * The PUT body. Fields without an input on this page (task types, seeker
 * review, qualification window, live date) are sent back unchanged.
 */
export function toSettingsUpdate(
  values: SettingsFormValues,
  settings: T_referral_settings,
): T_referral_settings_update {
  const seeker = settings.program === "seeker";
  return {
    enabled: values.enabled,
    registrationReward: parse(values.registrationReward, 0),
    referralReward: parse(values.referralReward, 0),
    minimumTaskAmount: parse(values.minimumTaskAmount, 100),
    unlimitedReferrals: values.unlimitedReferrals,
    maxSuccessfulReferrals: values.unlimitedReferrals
      ? null
      : parse(values.maxSuccessfulReferrals, 0) || null,
    holdingPeriodDays: parse(values.holdingPeriodDays, 7),
    cashbackUsagePercent: seeker
      ? parse(values.cashbackUsagePercent, 50)
      : null,
    withdrawalEnabled: seeker ? false : values.withdrawalEnabled,
    eligibleTaskTypes: settings.eligibleTaskTypes,
    requireSeekerReview: settings.requireSeekerReview,
    qualificationWindowDays: settings.qualificationWindowDays,
    velocityLimit24h: parse(values.velocityLimit24h, 10),
    minimumWithdrawalAmount: seeker
      ? 0
      : parse(values.minimumWithdrawalAmount, 0),
    ...(settings.programLiveFrom
      ? { programLiveFrom: settings.programLiveFrom }
      : {}),
  };
}
