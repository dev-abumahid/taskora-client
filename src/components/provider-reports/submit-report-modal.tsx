import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetReportableUsersQuery,
  useSubmitReportMutation,
} from "@/redux/apis/report.api";
import type { T_report_reason } from "@/types/report";
import { ArrowRight, CircleAlert, LoaderCircle } from "lucide-react";
import { useForm } from "react-hook-form";
import { REPORT_REASONS } from "./report-constants";

type ReportFormValues = {
  subjectUserId: string;
  reportKind: T_report_reason | "";
  description: string;
};

type SubmitReportModalProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  isFromSeekerSide?: boolean;
  onSubmitted?: (message: string) => void;
};

/**
 * Confidential report modal converted from old_flutter report_page.dart.
 * Fetches reportable users (GET /reports/reportable-users) and submits via POST /reports.
 */
export function SubmitReportModal({
  open,
  onOpenChange,
  isFromSeekerSide = false,
  onSubmitted,
}: SubmitReportModalProps) {
  const userRoleLabel = isFromSeekerSide ? "Provider" : "Seeker";

  const {
    data: users = [],
    isLoading: loadingUsers,
    isError: usersError,
  } = useGetReportableUsersQuery(
    { page: 1, limit: 20, sortBy: "createdAt", order: "DESC" },
    { skip: !open },
  );

  const [submitReport, { isLoading: isSubmitting }] = useSubmitReportMutation();

  const {
    register,
    handleSubmit,
    setError,
    reset,
    formState: { errors },
  } = useForm<ReportFormValues>({
    defaultValues: {
      subjectUserId: "",
      reportKind: "",
      description: "",
    },
  });

  const handleClose = (nextOpen: boolean) => {
    if (!nextOpen) {
      reset();
    }
    onOpenChange(nextOpen);
  };

  const onSubmit = async (values: ReportFormValues) => {
    if (!values.reportKind) {
      setError("reportKind", { message: "Please select a reason." });
      return;
    }

    try {
      const message = await submitReport({
        subjectUserId: values.subjectUserId,
        reportKind: values.reportKind,
        description: values.description.trim(),
        attachments: [],
      }).unwrap();
      reset();
      onOpenChange(false);
      onSubmitted?.(message);
    } catch (error) {
      setError("root", {
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit report. Please try again.",
        ),
      });
    }
  };

  const errorMessage =
    errors.root?.message ??
    errors.subjectUserId?.message ??
    errors.reportKind?.message ??
    errors.description?.message;

  return (
    <Dialog open={open} onOpenChange={handleClose}>
      <DialogContent className="sm:max-w-[512px]">
        <DialogHeader className="border-b pb-4">
          <DialogTitle className="text-xl font-bold">Report</DialogTitle>
          <DialogDescription>
            Submit a confidential report to help us keep the community safe.
          </DialogDescription>
        </DialogHeader>

        <form
          noValidate
          onSubmit={handleSubmit(onSubmit)}
          className="flex flex-col gap-4 pt-2"
        >
          {/* Select User */}
          <div className="flex flex-col gap-1.5">
            <label
              htmlFor="report-user"
              className="text-sm font-medium text-foreground"
            >
              Select {userRoleLabel}
            </label>
            {loadingUsers ? (
              <Skeleton className="h-10 w-full rounded-md" />
            ) : usersError ? (
              <p className="text-xs text-destructive">
                Error loading users to report.
              </p>
            ) : users.length === 0 ? (
              <p className="py-1 text-sm text-muted-foreground">
                No users found to report.
              </p>
            ) : (
              <select
                id="report-user"
                disabled={isSubmitting}
                className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none disabled:opacity-50"
                {...register("subjectUserId", {
                  required: "Please select a user.",
                })}
              >
                <option value="">Select {userRoleLabel}</option>
                {users.map((u) => (
                  <option key={u.value} value={u.value}>
                    {u.label}
                  </option>
                ))}
              </select>
            )}
          </div>

          {/* Reason */}
          <div className="flex flex-col gap-1.5">
            <label
              htmlFor="report-reason"
              className="text-sm font-medium text-foreground"
            >
              Reason for report
            </label>
            <select
              id="report-reason"
              disabled={isSubmitting}
              className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none disabled:opacity-50"
              {...register("reportKind", {
                required: "Please select a reason.",
              })}
            >
              <option value="">Select Reason</option>
              {REPORT_REASONS.map((reason) => (
                <option key={reason.value} value={reason.value}>
                  {reason.label}
                </option>
              ))}
            </select>
          </div>

          {/* Description */}
          <div className="flex flex-col gap-1.5">
            <label
              htmlFor="report-description"
              className="text-sm font-medium text-foreground"
            >
              Description
            </label>
            <Textarea
              id="report-description"
              rows={5}
              placeholder="Explain the issue in detail..."
              disabled={isSubmitting}
              className="resize-y"
              {...register("description", {
                validate: (val) =>
                  val.trim() !== "" || "Please provide a description.",
              })}
            />
          </div>

          {errorMessage && (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-destructive/40 bg-destructive/10 p-3 text-xs font-medium text-destructive"
            >
              <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
              <span>{errorMessage}</span>
            </div>
          )}

          <div className="pt-1">
            <Button
              type="submit"
              disabled={isSubmitting}
              className="h-10 w-full"
            >
              {isSubmitting ? (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              ) : null}
              Submit Report
              {!isSubmitting && (
                <ArrowRight className="size-4" aria-hidden />
              )}
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
