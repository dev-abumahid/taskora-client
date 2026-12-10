import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import type { T_referral_program } from "@/types/admin-referral";
import { useFormContext, useWatch } from "react-hook-form";
import { RolePill } from "./role-pill";
import type { SettingsFormValues } from "./settings-form-values";
import { SettingsSwitchRow } from "./settings-switch-row";

type ProgramStatusCardProps = {
  program: T_referral_program;
  currency: string;
};

/** Program name, Active / Paused state and the master switch. */
export function ProgramStatusCard({
  program,
  currency,
}: ProgramStatusCardProps) {
  const { control } = useFormContext<SettingsFormValues>();
  const enabled = useWatch({ control, name: "enabled" });
  const name = program === "seeker" ? "Seeker" : "Provider";

  return (
    <section className="space-y-4 rounded-xl border bg-card p-5 shadow-xs">
      <div className="flex flex-wrap items-center gap-2">
        <RolePill role={program} />
        <UserStatusBadge status={enabled ? "active" : "suspended"} />
      </div>
      <div>
        <h2 className="text-lg font-semibold text-foreground">
          {name} Referral Program
        </h2>
        <p className="text-sm text-muted-foreground">
          Currency: {currency} • When disabled, referral links and reward
          distribution are paused.
        </p>
      </div>
      <SettingsSwitchRow
        name="enabled"
        label={enabled ? "Program Enabled" : "Program Paused"}
        description={
          enabled
            ? "New referrals earn rewards under the rules below."
            : "Referral links and rewards are on hold until re-enabled."
        }
      />
    </section>
  );
}
