import { RewardsContent } from "@/components/provider-referrals/rewards-content";

/** Rewards & Referrals: cashback progress, wallet balances, history, sharing. */
export default function SeekerWalletPage() {
  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="font-sans text-xl font-semibold text-foreground">
        Rewards &amp; Referrals
      </h1>
      <RewardsContent program="seeker" />
    </div>
  );
}
