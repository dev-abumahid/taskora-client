import type { T_referral_program } from "@/types/admin-referral";
import { Gift, Landmark, ShieldCheck, WalletCards } from "lucide-react";
import { useFormContext, useWatch } from "react-hook-form";
import { ReferralSectionCard } from "./referral-section-card";
import type { SettingsFormValues } from "./settings-form-values";
import { SettingsNumberField } from "./settings-number-field";
import { SettingsSwitchRow } from "./settings-switch-row";

const GRID = "grid gap-4 md:grid-cols-2 xl:grid-cols-3";

/** Welcome bonus, referrer bonus and the qualifying task amount. */
export function RewardAmountsSection({
  program,
}: {
  program: T_referral_program;
}) {
  const seeker = program === "seeker";
  return (
    <ReferralSectionCard
      title="Dual Reward Amounts & Milestone"
      description="Rewards granted when the referred user completes qualifying tasks"
      icon={Gift}
    >
      <div className={GRID}>
        <SettingsNumberField
          name="registrationReward"
          label="New User Welcome Bonus"
          prefix="$"
          placeholder={seeker ? "15" : "25"}
          helper={`Awarded to the new ${program} after completing milestone task`}
        />
        <SettingsNumberField
          name="referralReward"
          label="Referrer Bonus"
          prefix="$"
          placeholder={seeker ? "10" : "15"}
          helper="Awarded to referrer when invited friend completes milestone task"
        />
        <SettingsNumberField
          name="minimumTaskAmount"
          label="Minimum Qualifying Task Amount"
          prefix="$"
          placeholder="100"
          helper="Minimum total task value required to unlock bonuses"
        />
      </div>
    </ReferralSectionCard>
  );
}

/** Referral cap, holding period and 24-hour velocity limit. */
export function ReferralLimitsSection() {
  const { control } = useFormContext<SettingsFormValues>();
  const unlimited = useWatch({ control, name: "unlimitedReferrals" });
  return (
    <ReferralSectionCard
      title="Referral Limits & Holding Window"
      description="Fraud protection holding window and maximum successful referrals per user"
      icon={ShieldCheck}
    >
      <div className="space-y-4">
        <SettingsSwitchRow
          name="unlimitedReferrals"
          label="Unlimited Referrals"
          description={
            unlimited
              ? "Referrers can earn bonuses for an unlimited number of successful invites."
              : "Referrers stop earning once they reach the cap below."
          }
        />
        <div className={GRID}>
          {!unlimited && (
            <SettingsNumberField
              name="maxSuccessfulReferrals"
              label="Max Referrals Cap"
              placeholder="5"
              integer
              min={1}
              helper="Max successful referrals a single user can earn rewards for"
              skip={(values) => values.unlimitedReferrals}
            />
          )}
          <SettingsNumberField
            name="holdingPeriodDays"
            label="Reward Holding Period"
            suffix="Days"
            placeholder="7"
            integer
            helper="Days reward stays PENDING before moving to AVAILABLE"
          />
          <SettingsNumberField
            name="velocityLimit24h"
            label="24-Hour Velocity Limit"
            suffix="Invites"
            placeholder="10"
            integer
            helper="Max referrals allowed per user in 24 hours"
          />
        </div>
      </div>
    </ReferralSectionCard>
  );
}

/** Seekers: how much of a booking cashback may pay for. */
export function CashbackUsageSection() {
  return (
    <ReferralSectionCard
      title="Cashback Usage & Redemption"
      description="How seekers can redeem their promotional cashback credits on services"
      icon={WalletCards}
    >
      <div className="grid gap-4 md:grid-cols-2">
        <SettingsNumberField
          name="cashbackUsagePercent"
          label="Max Checkout Cashback Usage (%)"
          suffix="%"
          placeholder="50"
          max={100}
          helper="Max % of job price payable using wallet cashback balance"
        />
        <div className="space-y-1 rounded-lg border bg-muted/40 p-3">
          <p className="text-xs text-muted-foreground">Wallet Type</p>
          <p className="text-sm font-semibold text-foreground">
            Cashback Credit (Non-Withdrawable)
          </p>
          <p className="text-xs text-muted-foreground">
            Seeker rewards can only be applied towards booking services
          </p>
        </div>
      </div>
    </ReferralSectionCard>
  );
}

/** Providers: cash-out switch and minimum withdrawal. */
export function WithdrawalRulesSection() {
  return (
    <ReferralSectionCard
      title="Provider Payout & Withdrawal Rules"
      description="Withdrawable earnings thresholds and cashout rules"
      icon={Landmark}
    >
      <div className="grid gap-4 md:grid-cols-2">
        <SettingsSwitchRow
          name="withdrawalEnabled"
          label="Withdrawal Enabled"
          description="Allow providers to transfer Available funds to connected Stripe account"
        />
        <SettingsNumberField
          name="minimumWithdrawalAmount"
          label="Minimum Withdrawal Amount"
          prefix="$"
          placeholder="10"
          helper="Minimum available balance needed to submit a payout request"
        />
      </div>
    </ReferralSectionCard>
  );
}
