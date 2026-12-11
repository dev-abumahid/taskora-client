import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUpdateReferralSettingsMutation } from "@/redux/apis/admin-referral.api";
import type { T_referral_settings } from "@/types/admin-referral";
import { LoaderCircle, Save, Undo2 } from "lucide-react";
import { FormProvider, useForm } from "react-hook-form";
import {
  CashbackUsageSection,
  ReferralLimitsSection,
  RewardAmountsSection,
  WithdrawalRulesSection,
} from "./program-settings-sections";
import { ProgramStatusCard } from "./program-status-card";
import {
  toSettingsFormValues,
  toSettingsUpdate,
  type SettingsFormValues,
} from "./settings-form-values";

type ProgramSettingsFormProps = {
  settings: T_referral_settings;
  onNotice: (message: string) => void;
};

/** Editable rules of one referral program, saved with PUT. */
export function ProgramSettingsForm({
  settings,
  onNotice,
}: ProgramSettingsFormProps) {
  const [updateSettings, { isLoading, error, reset: resetRequest }] =
    useUpdateReferralSettingsMutation();
  const form = useForm<SettingsFormValues>({
    defaultValues: toSettingsFormValues(settings),
  });
  const {
    handleSubmit,
    reset,
    formState: { isDirty },
  } = form;

  const submit = handleSubmit(async (values) => {
    const result = await updateSettings({
      program: settings.program,
      body: toSettingsUpdate(values, settings),
    });
    if ("error" in result) return;
    reset(toSettingsFormValues(result.data));
    onNotice(
      `${settings.program.toUpperCase()} referral settings updated successfully!`,
    );
  });

  const discard = () => {
    reset();
    resetRequest();
    onNotice("Form changes discarded");
  };

  return (
    <FormProvider {...form}>
      <form onSubmit={submit} noValidate className="space-y-6">
        <ProgramStatusCard
          program={settings.program}
          currency={settings.currency}
        />
        <RewardAmountsSection program={settings.program} />
        <ReferralLimitsSection />
        {settings.program === "seeker" ? (
          <CashbackUsageSection />
        ) : (
          <WithdrawalRulesSection />
        )}

        <div className="sticky bottom-0 z-10 -mx-1 flex flex-col gap-3 rounded-xl border bg-card/95 p-3 shadow-sm backdrop-blur sm:flex-row sm:items-center sm:justify-between">
          <p
            role={error ? "alert" : undefined}
            className={
              error
                ? "text-sm text-destructive"
                : "text-xs text-muted-foreground"
            }
          >
            {error
              ? `Failed to update settings: ${getApiErrorMessage(error, "please try again.")}`
              : isDirty
                ? "You have unsaved changes."
                : "All changes saved."}
          </p>
          <div className="flex flex-wrap gap-2 sm:shrink-0">
            <Button
              type="button"
              variant="outline"
              className="flex-1 sm:flex-none"
              disabled={!isDirty || isLoading}
              onClick={discard}
            >
              <Undo2 aria-hidden />
              Discard Changes
            </Button>
            <Button
              type="submit"
              className="flex-1 sm:flex-none"
              disabled={isLoading}
            >
              {isLoading ? (
                <LoaderCircle className="animate-spin" aria-hidden />
              ) : (
                <Save aria-hidden />
              )}
              Save Settings
            </Button>
          </div>
        </div>
      </form>
    </FormProvider>
  );
}
