import type { T_referral_summary } from "@/types/wallet";
import { EmailInviteForm } from "./email-invite-form";
import { ReferredProvidersCard } from "./referred-providers-card";
import { ShareLinkCard } from "./share-link-card";

/** "Referred Providers" tab: share + invite on the left, the list on the right. */
export function ReferralsSection({ summary }: { summary: T_referral_summary }) {
  return (
    <div className="grid items-start gap-4 lg:grid-cols-2 lg:gap-6 [&>*]:min-w-0">
      <div className="flex min-w-0 flex-col gap-4">
        <ShareLinkCard
          referralCode={summary.referralCode}
          referralLink={summary.shareLink}
          registrationReward={summary.programRules.registrationReward}
        />
        <EmailInviteForm />
      </div>
      <ReferredProvidersCard />
    </div>
  );
}
