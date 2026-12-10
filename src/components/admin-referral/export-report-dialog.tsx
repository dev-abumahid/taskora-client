import {
  toDay,
  type T_date_range,
} from "@/components/provider-referrals/date-range";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { getApiErrorMessage } from "@/lib/api-error";
import { downloadBase64 } from "@/lib/download";
import { useExportReferralReportMutation } from "@/redux/apis/admin-referral.api";
import type { T_referral_program } from "@/types/admin-referral";
import {
  Download,
  Infinity as Both,
  LoaderCircle,
  UserSearch,
  Wrench,
} from "lucide-react";
import { useForm, useWatch } from "react-hook-form";
import { ChoiceCards, type T_choice } from "./choice-cards";
import { lastDays } from "./use-referral-range";

type ExportValues = T_date_range & { program: "" | T_referral_program };

const PROGRAMS: T_choice[] = [
  {
    value: "",
    title: "Both Programs",
    subtitle: "Combined report",
    icon: Both,
  },
  {
    value: "provider",
    title: "Provider",
    subtitle: "Cash rewards",
    icon: Wrench,
  },
  {
    value: "seeker",
    title: "Seeker",
    subtitle: "Cashback credits",
    icon: UserSearch,
  },
];

const PRESETS = [
  { label: "Last 7 Days", days: 7 },
  { label: "Last 30 Days", days: 30 },
];

type ExportReportDialogProps = {
  open: boolean;
  /** Starts from the range shown on the page. */
  initialRange: T_date_range;
  onClose: () => void;
  onDownloaded: (message: string) => void;
};

/** Pick a program and dates, then download the referral report as CSV. */
export function ExportReportDialog({
  open,
  initialRange,
  onClose,
  onDownloaded,
}: ExportReportDialogProps) {
  const [exportReport, { isLoading, error, reset: resetRequest }] =
    useExportReferralReportMutation();
  const {
    register,
    handleSubmit,
    setValue,
    getValues,
    control,
    setError,
    formState: { errors },
  } = useForm<ExportValues>({
    values: { program: "", ...initialRange },
    resetOptions: { keepDirtyValues: true },
  });
  const [from, to] = useWatch({ control, name: ["from", "to"] });
  const today = toDay(new Date());

  const close = () => {
    if (isLoading) return;
    resetRequest();
    onClose();
  };

  const submit = handleSubmit(async ({ program, from, to }) => {
    const result = await exportReport({
      from,
      to,
      ...(program ? { program } : {}),
    });
    if ("error" in result) return;
    const file = result.data;
    if (!file.contentBase64) {
      setError("root", {
        message: "Report generated but received empty content.",
      });
      return;
    }
    downloadBase64(file.contentBase64, file.filename, file.mimeType);
    onDownloaded(
      `Report "${file.filename}" downloaded successfully (${file.rowCount} rows).`,
    );
    close();
  });

  const message =
    errors.root?.message ??
    (error ? getApiErrorMessage(error, "Could not generate the report.") : "");

  return (
    <Dialog open={open} onOpenChange={(next) => !next && close()}>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Export Referral Report</DialogTitle>
          <DialogDescription>
            Download referral activity as a CSV file.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={submit} noValidate className="space-y-5">
          <ChoiceCards
            legend="Target Program"
            choices={PROGRAMS}
            registration={register("program")}
          />

          <fieldset className="space-y-3">
            <legend className="mb-2 text-sm font-medium text-foreground">
              Date Range
            </legend>
            <div className="flex flex-wrap gap-2">
              {PRESETS.map(({ label, days }) => {
                const preset = lastDays(days);
                const active = from === preset.from && to === preset.to;
                return (
                  <Button
                    key={days}
                    type="button"
                    size="sm"
                    variant={active ? "default" : "outline"}
                    className="rounded-full"
                    aria-pressed={active}
                    onClick={() => {
                      setValue("from", preset.from, { shouldValidate: true });
                      setValue("to", preset.to, { shouldValidate: true });
                    }}
                  >
                    {label}
                  </Button>
                );
              })}
            </div>
            <div className="grid grid-cols-2 gap-2">
              <label className="flex flex-col gap-1 text-xs text-muted-foreground">
                From
                <Input
                  type="date"
                  max={today}
                  aria-invalid={Boolean(errors.from)}
                  {...register("from", { required: true })}
                />
              </label>
              <label className="flex flex-col gap-1 text-xs text-muted-foreground">
                To
                <Input
                  type="date"
                  max={today}
                  aria-invalid={Boolean(errors.to)}
                  {...register("to", {
                    required: true,
                    validate: (value) => value >= getValues("from"),
                  })}
                />
              </label>
            </div>
            {(errors.from || errors.to) && (
              <p role="alert" className="text-xs text-destructive">
                Pick a start date and an end date on or after it.
              </p>
            )}
          </fieldset>

          {message && (
            <p
              role="alert"
              className="rounded-lg border border-destructive/30 bg-destructive/10 px-3 py-2 text-sm text-destructive"
            >
              {message}
            </p>
          )}

          <DialogFooter>
            <DialogClose asChild>
              <Button type="button" variant="outline" disabled={isLoading}>
                Cancel
              </Button>
            </DialogClose>
            <Button type="submit" disabled={isLoading}>
              {isLoading ? (
                <LoaderCircle className="animate-spin" aria-hidden />
              ) : (
                <Download aria-hidden />
              )}
              {isLoading ? "Generating..." : "Download CSV"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
