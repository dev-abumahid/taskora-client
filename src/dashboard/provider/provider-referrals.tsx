import { RewardsContent } from "@/components/provider-referrals/rewards-content";
import { RequireAuth } from "@/components/shared/require-auth";

/** Rewards & Referrals: reward progress, wallet balances, history, sharing. */
export default function ProviderReferralsPage() {
  return (
    <RequireAuth>
      <div className="flex flex-col gap-6 py-4 lg:py-6">
        <h1 className="font-sans text-xl font-semibold text-foreground">
          Rewards &amp; Referrals
        </h1>
        <RewardsContent />
      </div>
    </RequireAuth>
  );
}
