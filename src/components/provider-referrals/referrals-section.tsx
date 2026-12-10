import type { T_referral_summary } from "@/types/wallet";
import { EmailInviteForm } from "./email-invite-form";
import { ReferredProvidersCard } from "./referred-providers-card";
import type { T_reward_program } from "./reward-programs";
import { ShareLinkCard } from "./share-link-card";

type ReferralsSectionProps = {
  summary: T_referral_summary;
  program?: T_reward_program;
};

/** Referral tab: share + invite on the left, the referred list on the right. */
export function ReferralsSection({
  summary,
  program = "provider",
}: ReferralsSectionProps) {
  // Providers quote their registration reward, seekers the referral reward
  // (15 when not set), as the Flutter pages did.
  const reward =
    program === "seeker"
      ? summary.programRules.referralReward || 15
      : summary.programRules.registrationReward;
  return (
    <div className="grid items-start gap-4 lg:grid-cols-2 lg:gap-6 *:min-w-0">
      <div className="flex min-w-0 flex-col gap-4">
        <ShareLinkCard
          referralCode={summary.referralCode}
          referralLink={summary.shareLink}
          reward={reward}
          program={program}
        />
        <EmailInviteForm />
      </div>
      <ReferredProvidersCard program={program} />
    </div>
  );
}
