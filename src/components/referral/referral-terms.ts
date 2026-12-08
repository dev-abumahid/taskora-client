import { formatCurrency } from "@/lib/format";
import type {
  T_referral_program,
  T_referral_program_type,
} from "@/types/referral";

/** Used when the API omits a program (same values as the Flutter app). */
const FALLBACK_PROGRAMS: Record<T_referral_program_type, T_referral_program> = {
  seeker: {
    program: "seeker",
    enabled: true,
    registrationReward: 15,
    referralReward: 10,
    minimumTaskAmount: 200,
    holdingPeriodDays: 7,
    currency: "AUD",
  },
  provider: {
    program: "provider",
    enabled: true,
    registrationReward: 25,
    referralReward: 15,
    minimumTaskAmount: 100,
    holdingPeriodDays: 7,
    currency: "AUD",
  },
};

/** Minimum value of each eligible task (not part of the programs API). */
export const MIN_TASK_VALUE = "$30";

type ProgramText = {
  /** Sign-up reward: Welcome Credit (seekers) / Registration Bonus (providers). */
  registrationReward: string;
  referralReward: string;
  /** Spend / earnings needed to unlock the rewards. */
  minimum: string;
  holdingPeriod: string;
  /** Adjective form, e.g. "7-day". */
  holdingPeriodShort: string;
};

/** Display-ready referral terms for both audiences. */
export type ReferralTerms = {
  seeker: ProgramText;
  provider: ProgramText;
  /**
   * One value when both audiences match, otherwise
   * "X (Seekers) or Y (Providers)".
   */
  both: (key: keyof ProgramText) => string;
};

function toText(program: T_referral_program): ProgramText {
  const money = (amount: number) => formatCurrency(amount, program.currency);
  const days = program.holdingPeriodDays;
  return {
    registrationReward: money(program.registrationReward),
    referralReward: money(program.referralReward),
    minimum: money(program.minimumTaskAmount),
    holdingPeriod: `${days} ${days === 1 ? "day" : "days"}`,
    holdingPeriodShort: `${days}-day`,
  };
}

export function buildReferralTerms(
  programs: T_referral_program[] = [],
): ReferralTerms {
  const find = (type: T_referral_program_type) =>
    programs.find((item) => item.program === type) ?? FALLBACK_PROGRAMS[type];

  const seeker = toText(find("seeker"));
  const provider = toText(find("provider"));

  return {
    seeker,
    provider,
    both: (key) =>
      seeker[key] === provider[key]
        ? seeker[key]
        : `${seeker[key]} (Seekers) or ${provider[key]} (Providers)`,
  };
}
