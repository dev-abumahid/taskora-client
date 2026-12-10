import { formatMoney } from "@/lib/format";
import type { T_reward_qualifying_job } from "@/types/admin-referral";
import { BriefcaseBusiness, ExternalLink } from "lucide-react";
import { RewardDetailSection } from "./reward-detail-section";

type RewardQualifyingJobsProps = {
  jobs: T_reward_qualifying_job[];
  currency: string;
};

/** Tasks and payments that earned the reward. */
export function RewardQualifyingJobs({
  jobs,
  currency,
}: RewardQualifyingJobsProps) {
  const money = (amount: number) => formatMoney(amount, currency);
  return (
    <RewardDetailSection
      title="Qualifying Task & Transaction"
      icon={BriefcaseBusiness}
    >
      <ul className="space-y-2">
        {jobs.map((job) => (
          <li key={job.id} className="space-y-2 rounded-lg bg-muted/50 p-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="flex min-w-0 items-center gap-2">
                <span className="rounded bg-primary/10 px-1.5 py-0.5 font-mono text-[0.65rem] font-bold text-primary">
                  {job.jobRef ?? "TASK"}
                </span>
                <span className="truncate text-sm font-semibold text-foreground">
                  {job.jobTitle ?? "Completed Task"}
                </span>
              </span>
              <span className="text-xs font-semibold text-success">
                Counted: {money(job.countedAmount)}
              </span>
            </div>
            {job.payment && (
              <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
                <span>
                  Payment: {money(job.payment.amount)} (
                  {job.payment.method ?? "stripe"})
                </span>
                <span>Platform Fee: {money(job.payment.platformFee)}</span>
                {job.payment.invoiceUrl && (
                  <a
                    href={job.payment.invoiceUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1 font-semibold text-primary hover:underline"
                  >
                    Invoice
                    <ExternalLink className="size-3" aria-hidden />
                  </a>
                )}
              </div>
            )}
          </li>
        ))}
      </ul>
    </RewardDetailSection>
  );
}
