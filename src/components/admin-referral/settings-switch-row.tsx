import { ToggleSwitch } from "@/components/shared/toggle-switch";
import { useId } from "react";
import { useController, useFormContext } from "react-hook-form";
import type { SettingsFormValues } from "./settings-form-values";

type SettingsSwitchRowProps = {
  name: "enabled" | "unlimitedReferrals" | "withdrawalEnabled";
  label: string;
  description: string;
};

/** A boolean setting with its label and explanation. */
export function SettingsSwitchRow({
  name,
  label,
  description,
}: SettingsSwitchRowProps) {
  const id = useId();
  const { control } = useFormContext<SettingsFormValues>();
  const { field } = useController({ control, name });

  return (
    <div className="flex items-start justify-between gap-4 rounded-lg border p-3">
      <div className="space-y-0.5">
        <p id={id} className="text-sm font-medium text-foreground">
          {label}
        </p>
        <p className="text-xs text-muted-foreground">{description}</p>
      </div>
      <ToggleSwitch
        checked={field.value}
        onChange={field.onChange}
        labelledBy={id}
      />
    </div>
  );
}
