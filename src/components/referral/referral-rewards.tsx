import { SectionHeading } from "@/components/shared/section-heading";
import { BriefcaseBusiness, User, type LucideIcon } from "lucide-react";
import type { ReferralTerms } from "./referral-terms";

type RewardLine = { amount: string; title: string; subtitle: string };

type RewardCardProps = {
  title: string;
  label: string;
  labelIcon: LucideIcon;
  image: string;
  rewards: RewardLine[];
};

function RewardCard({
  title,
  label,
  labelIcon: LabelIcon,
  image,
  rewards,
}: RewardCardProps) {
  return (
    <article className="overflow-hidden rounded-3xl border bg-card shadow-xl shadow-primary/5">
      <div className="relative h-45 bg-linear-to-br from-primary/10 to-primary/20 lg:h-52.5">
        <img
          src={image}
          alt=""
          loading="lazy"
          className="absolute top-2 right-3 bottom-0 h-[calc(100%-0.5rem)] w-auto object-contain object-bottom-right lg:top-3 lg:right-7 lg:h-[calc(100%-0.75rem)]"
        />
        <span className="absolute top-4.5 left-4.5 flex items-center gap-1.5 rounded-full bg-primary px-3.5 py-1.75 text-[0.8rem] font-bold text-primary-foreground shadow-lg shadow-primary/35">
          <LabelIcon className="size-4" aria-hidden />
          {label}
        </span>
      </div>

      <div className="flex flex-col gap-3.5 px-4.5 pt-5 pb-5.5 lg:p-6.5">
        <h3 className="text-2xl font-bold text-foreground lg:text-[1.75rem]">
          {title}
        </h3>
        <ul className="flex flex-col gap-3.5">
          {rewards.map((reward) => (
            <li
              key={reward.title}
              className="flex items-center gap-3 rounded-2xl border bg-accent/50 p-3 lg:gap-4 lg:p-3.5"
            >
              <span className="flex min-w-16 shrink-0 items-center justify-center rounded-[0.8rem] bg-linear-to-br from-brand-deep to-brand-deep-end px-1.5 py-2.5 text-[1.45rem] font-bold text-brand-deep-foreground lg:min-w-19.5 lg:px-2 lg:py-3 lg:text-[1.75rem]">
                {reward.amount}
              </span>
              <span className="flex flex-col gap-0.5">
                <span className="text-base font-bold text-foreground lg:text-[1.0625rem]">
                  {reward.title}
                </span>
                <span className="text-[0.85rem] text-muted-foreground lg:text-[0.9rem]">
                  {reward.subtitle}
                </span>
              </span>
            </li>
          ))}
        </ul>
      </div>
    </article>
  );
}

/** Seeker and provider reward cards. */
export function ReferralRewards({ terms }: { terms: ReferralTerms }) {
  const { seeker, provider } = terms;

  return (
    <section className="px-5 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-300 flex-col gap-6.5 lg:gap-10">
        <SectionHeading
          eyebrow="Rewards"
          title="Rewards for "
          highlight="Everyone"
          description="Whether you hire or work on Taskora, there's a reward waiting for you."
          align="center"
        />
        <div className="grid gap-5 md:grid-cols-2 lg:gap-6">
          <RewardCard
            title="Seeker Rewards"
            label="For Service Seekers"
            labelIcon={User}
            image="/images/referral/seeker.webp"
            rewards={[
              {
                amount: seeker.registrationReward,
                title: "Welcome Credit",
                subtitle: `After reaching ${seeker.minimum}+ in total spending`,
              },
              {
                amount: seeker.referralReward,
                title: "per Successful Referral",
                subtitle: `For each friend who completes ${seeker.minimum}+ spend!`,
              },
            ]}
          />
          <RewardCard
            title="Provider Rewards"
            label="For Service Providers"
            labelIcon={BriefcaseBusiness}
            image="/images/referral/provider.webp"
            rewards={[
              {
                amount: provider.registrationReward,
                title: "Registration Bonus",
                subtitle: `After completing ${provider.minimum}+ worth of jobs`,
              },
              {
                amount: provider.referralReward,
                title: "per Successful Referral",
                subtitle: `For each referred provider who completes ${provider.minimum}+`,
              },
            ]}
          />
        </div>
      </div>
    </section>
  );
}
