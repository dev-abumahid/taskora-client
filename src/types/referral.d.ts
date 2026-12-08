export type T_referral_program_type = "provider" | "seeker";

/** One program from GET /referrals/programs. Amounts are whole currency units. */
export type T_referral_program = {
  program: T_referral_program_type;
  enabled: boolean;
  registrationReward: number;
  referralReward: number;
  minimumTaskAmount: number;
  holdingPeriodDays: number;
  currency: string;
};

export type T_referral_programs = {
  globalEnabled: boolean;
  programs: T_referral_program[];
};
