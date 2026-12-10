import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetReferralSettingsQuery } from "@/redux/apis/admin-referral.api";
import type { T_referral_program } from "@/types/admin-referral";
import { ProgramSettingsForm } from "./program-settings-form";

type ProgramSettingsPanelProps = {
  program: T_referral_program;
  onNotice: (message: string) => void;
};

/** Loads one program's settings, then shows its form. */
export function ProgramSettingsPanel({
  program,
  onNotice,
}: ProgramSettingsPanelProps) {
  const { data, isLoading, isError, refetch } =
    useGetReferralSettingsQuery(program);

  return (
    <QueryState
      isLoading={isLoading}
      isError={isError && !data}
      isEmpty={!data}
      onRetry={refetch}
      loading={
        <div className="space-y-6" aria-busy="true">
          <Skeleton className="h-40 rounded-xl" />
          <Skeleton className="h-56 rounded-xl" />
          <Skeleton className="h-56 rounded-xl" />
        </div>
      }
      errorMessage={`Failed to load ${program} referral settings.`}
      emptyMessage=""
      className="rounded-xl border bg-card"
    >
      {data && (
        // Remount when the saved settings change (e.g. after a refetch).
        <ProgramSettingsForm
          key={JSON.stringify(data)}
          settings={data}
          onNotice={onNotice}
        />
      )}
    </QueryState>
  );
}
