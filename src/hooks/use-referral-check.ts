import { useLazyValidateReferralCodeQuery } from "@/redux/apis/auth.api";
import type { T_referral_validation } from "@/types/auth";

const roleLabel = (role: string) =>
  role === "provider" ? "Provider" : "Seeker";

/** Checks a referral code against GET /referrals/validate/:code. */
export function useReferralCheck() {
  const [validate, { isFetching }] = useLazyValidateReferralCodeQuery();

  /** The code's program, or null when the code is invalid. */
  const lookup = async (
    code: string,
  ): Promise<T_referral_validation | null> => {
    const result = await validate(code);
    return result.data?.data.valid ? result.data.data : null;
  };

  /** Error message if the code can't be used for `role`, else null. */
  const checkForRole = async (code: string, role: string) => {
    const referral = await lookup(code);
    if (!referral) return "Referral code is invalid";
    if (referral.program && referral.program !== role) {
      const name = roleLabel(referral.program);
      return `This referral code is valid for ${name} accounts only. Please select ${name} to create your account.`;
    }
    return null;
  };

  return { lookup, checkForRole, isChecking: isFetching };
}
