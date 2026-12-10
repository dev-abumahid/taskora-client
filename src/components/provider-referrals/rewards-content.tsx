import { QueryState } from "@/components/shared/query-state";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useTabParam } from "@/hooks/use-tab-param";
import {
  useGetReferralProgressQuery,
  useGetReferralSummaryQuery,
  useGetWalletSummaryQuery,
} from "@/redux/apis/wallet.api";
import { ReferralRewardCard } from "./referral-reward-card";
import { ReferralsSection } from "./referrals-section";
import { RegistrationRewardCard } from "./registration-reward-card";
import { RewardHistorySection } from "./reward-history-section";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import { REWARDS_TAB_VALUES } from "./rewards-tabs";
import { RewardsSkeleton } from "./rewards-skeleton";
import { TransactionHistorySection } from "./transaction-history-section";

/** Flutter TabBar: light-blue pill behind the active tab, all tabs w600. */
const TAB_TRIGGER =
  "h-auto min-h-12 rounded-lg border-0 font-sans px-1.5 py-2 text-sm leading-tight font-semibold whitespace-normal text-muted-foreground data-[state=active]:bg-accent data-[state=active]:text-accent-foreground data-[state=active]:shadow-none sm:text-base dark:data-[state=active]:bg-accent dark:data-[state=active]:text-accent-foreground";

/** Reward cards, then reward history / transactions / referrals tabs. */
export function RewardsContent({
  program = "provider",
}: {
  program?: T_reward_program;
}) {
  const config = REWARD_PROGRAMS[program];
  const summary = useGetReferralSummaryQuery(undefined, {
    refetchOnMountOrArgChange: true,
  });
  // Fresher progress and balances; the summary's copies are the fallback.
  const { data: progress } = useGetReferralProgressQuery(undefined, {
    refetchOnMountOrArgChange: true,
  });
  const { data: wallet } = useGetWalletSummaryQuery(undefined, {
    refetchOnMountOrArgChange: true,
  });
  const [tab, setTab] = useTabParam(REWARDS_TAB_VALUES, "rewards");
  const data = summary.data;

  return (
    <QueryState
      isLoading={summary.isLoading}
      isError={summary.isError}
      isEmpty={!data}
      onRetry={summary.refetch}
      loading={<RewardsSkeleton />}
      errorMessage="Failed to load rewards & wallet data."
      emptyMessage="No rewards data yet."
      className="rounded-xl border bg-card"
    >
      {data && (
        <div className="flex flex-col gap-4 lg:gap-6">
          <div className="flex flex-col gap-4 lg:gap-6">
            <RegistrationRewardCard
              progress={progress ?? data.progress}
              rules={data.programRules}
              program={program}
            />
            <ReferralRewardCard
              wallet={wallet ?? data.wallet}
              rules={data.programRules}
              program={program}
            />
          </div>
          <Tabs
            value={tab}
            onValueChange={(value) => setTab(value as typeof tab)}
            className="gap-4"
          >
            <TabsList className="grid h-auto w-full grid-cols-3 gap-0 rounded-lg border bg-card p-0">
              {REWARDS_TAB_VALUES.map((value) => (
                <TabsTrigger key={value} value={value} className={TAB_TRIGGER}>
                  <span className="sm:hidden">{config.shortTabs[value]}</span>
                  <span className="hidden sm:inline">{config.tabs[value]}</span>
                </TabsTrigger>
              ))}
            </TabsList>
            <TabsContent value="rewards">
              <RewardHistorySection program={program} />
            </TabsContent>
            <TabsContent value="transactions">
              <TransactionHistorySection program={program} />
            </TabsContent>
            <TabsContent value="referred">
              <ReferralsSection summary={data} program={program} />
            </TabsContent>
          </Tabs>
        </div>
      )}
    </QueryState>
  );
}
