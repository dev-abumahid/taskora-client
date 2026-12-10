import { AdminStatCard } from "@/components/admin-shared/admin-stat-card";
import { formatMoney } from "@/lib/format";
import type {
  T_referral_overview,
  T_referral_revenue_report,
} from "@/types/admin-referral";
import {
  BriefcaseBusiness,
  Gift,
  HandCoins,
  PiggyBank,
  RotateCcw,
  ShieldCheck,
  TrendingUp,
  Users,
  WalletCards,
} from "lucide-react";
import type { ComponentProps } from "react";

type OverviewStatCardsProps = {
  overview: T_referral_overview;
  report: T_referral_revenue_report;
};

/** The nine headline figures of the referral programs. */
export function OverviewStatCards({
  overview,
  report,
}: OverviewStatCardsProps) {
  const money = (amount: number) => formatMoney(amount, report.currency);
  const { referrals } = overview;
  const rate =
    referrals.total > 0 ? (referrals.qualified / referrals.total) * 100 : 0;
  const loss = report.netPlatformRevenue < 0;
  const clear = overview.openFraudFlags === 0;

  const cards: ComponentProps<typeof AdminStatCard>[] = [
    {
      label: "Total Referrals",
      value: String(referrals.total),
      detail: `${referrals.qualified} Qualified (${rate.toFixed(0)}%)`,
      icon: Users,
      iconClassName: "bg-primary/10 text-primary",
    },
    {
      label: "Gross Transactions",
      value: money(report.grossTransactionVolume),
      detail: "Jobs Volume",
      icon: BriefcaseBusiness,
      iconClassName: "bg-chart-2/15 text-chart-2",
    },
    {
      label: "Platform Earnings",
      value: money(report.grossPlatformFee),
      detail: "Commission Fee",
      icon: TrendingUp,
      iconClassName: "bg-success/15 text-success",
    },
    {
      label: "Bonuses Paid",
      value: money(report.withdrawalsPaid),
      detail: `${overview.withdrawalsPaid.count} Payouts Processed`,
      icon: HandCoins,
      iconClassName: "bg-brand-orange/15 text-brand-orange",
    },
    {
      label: "Net Program Revenue",
      value: money(report.netPlatformRevenue),
      detail: loss ? "Growth Investment" : "Net Profit",
      icon: WalletCards,
      iconClassName: loss
        ? "bg-warning/15 text-warning"
        : "bg-success/15 text-success",
      valueClassName: loss ? "text-warning" : undefined,
      detailClassName: loss ? "text-warning" : "text-success",
    },
    {
      label: "Anti-Fraud Health",
      value: `${overview.openFraudFlags} Flags • ${overview.openDisputes} Disputes`,
      detail: clear ? "All Clear" : "Attention Needed",
      icon: ShieldCheck,
      iconClassName: clear
        ? "bg-success/15 text-success"
        : "bg-destructive/10 text-destructive",
      valueClassName: "text-lg",
      detailClassName: clear ? "text-success" : "text-destructive",
    },
    {
      label: "Unclaimed Rewards",
      value: money(report.availableRewardLiability),
      detail: "In User Wallets",
      icon: PiggyBank,
      iconClassName: "bg-chart-4/15 text-chart-4",
    },
    {
      label: "Reversed Rewards",
      value: money(report.rewardsReversed),
      detail: "Saved / Revoked",
      icon: RotateCcw,
      iconClassName: "bg-destructive/10 text-destructive",
    },
    {
      label: "Cashback Redeemed",
      value: money(overview.cashbackRedeemed.amount),
      detail: `${overview.cashbackRedeemed.count} Cashback Redeemed`,
      icon: Gift,
      iconClassName: "bg-chart-5/15 text-chart-5",
    },
  ];

  return (
    <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
      {cards.map((card) => (
        <AdminStatCard key={card.label} {...card} />
      ))}
    </div>
  );
}
