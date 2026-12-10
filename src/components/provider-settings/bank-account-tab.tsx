import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetBankDetailsQuery,
  useGetProviderCompletenessQuery,
  useGetStripeStatusQuery,
  useGetVerificationCaseQuery,
  useGetWorkInfoQuery,
  usePostStripeOnboardMutation,
  useSaveBankDetailsMutation,
} from "@/redux/apis/provider-settings.api";
import { cn } from "cn";
import {
  ArrowRight,
  CheckCircle2,
  Info,
  LoaderCircle,
  Lock,
  ShieldCheck,
} from "lucide-react";
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form";
import { SettingsAlert, SettingsCard } from "./settings-card";

type BankFormValues = {
  bankName: string;
  accountHolderName: string;
  bsbNumber: string;
  accountNumber: string;
};

/** Two-column Bank Account & Stripe Connect tab. */
export function BankAccountTab() {
  const { data: workInfo, isLoading: loadingWork } = useGetWorkInfoQuery();
  const { data: bankDetails, isLoading: loadingBank } = useGetBankDetailsQuery();
  const { data: completeness } = useGetProviderCompletenessQuery();
  const { data: verificationCase } = useGetVerificationCaseQuery();

  const [saveBank, { isLoading: isSaving }] = useSaveBankDetailsMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const hasWorkInfo = Boolean(workInfo?.exists);

  const isStripeLocked = !(
    completeness?.profile === "completed" &&
    completeness?.bankDetail === "completed" &&
    completeness?.verification === "completed" &&
    verificationCase?.status === "approved"
  );

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<BankFormValues>({
    defaultValues: {
      bankName: "",
      accountHolderName: "",
      bsbNumber: "",
      accountNumber: "",
    },
  });

  useEffect(() => {
    if (!bankDetails) return;
    reset({
      bankName: bankDetails.bankName,
      accountHolderName: bankDetails.accountHolderName,
      bsbNumber: bankDetails.bsbNumber,
      accountNumber: bankDetails.accountNumber,
    });
  }, [bankDetails, reset]);

  const onSubmit = async (values: BankFormValues) => {
    setFeedback(null);
    try {
      const message = await saveBank({
        isEdit: Boolean(bankDetails?.exists),
        payload: {
          bankName: values.bankName.trim(),
          accountHolderName: values.accountHolderName.trim(),
          bsbNumber: values.bsbNumber.trim(),
          accountNumber: values.accountNumber.trim(),
        },
      }).unwrap();
      setFeedback({ type: "success", message });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to save bank details.",
        ),
      });
    }
  };

  if (loadingWork || loadingBank) {
    return (
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2" aria-busy="true">
        <Skeleton className="h-80 rounded-xl" />
        <Skeleton className="h-80 rounded-xl" />
      </div>
    );
  }

  return (
    <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
      <SettingsCard
        title="Bank Account Details"
        description="Payout bank account for your completed services."
      >
        <form
          noValidate
          onSubmit={handleSubmit(onSubmit)}
          className="flex flex-col gap-4"
        >
          {!hasWorkInfo && (
            <div className="flex items-start gap-2 rounded-lg border border-warning/40 bg-warning/10 p-3 text-xs font-medium text-warning">
              <Info className="mt-0.5 size-4 shrink-0" aria-hidden />
              <span>
                Work Information Required: Please complete your Work Info
                section before providing bank account details.
              </span>
            </div>
          )}

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              Bank Name <span className="text-destructive">*</span>
            </label>
            <Input
              placeholder="Enter bank name"
              disabled={!hasWorkInfo || isSaving}
              {...register("bankName", { required: "Bank name is required" })}
            />
            {errors.bankName && (
              <span className="text-xs text-destructive">
                {errors.bankName.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              Account Holder Name <span className="text-destructive">*</span>
            </label>
            <Input
              placeholder="Enter holder name"
              disabled={!hasWorkInfo || isSaving}
              {...register("accountHolderName", {
                required: "Account holder name is required",
              })}
            />
            {errors.accountHolderName && (
              <span className="text-xs text-destructive">
                {errors.accountHolderName.message}
              </span>
            )}
          </div>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div className="flex flex-col gap-1.5">
              <label className="text-xs font-semibold text-foreground">
                BSB Number <span className="text-destructive">*</span>
              </label>
              <Input
                placeholder="Enter BSB"
                disabled={!hasWorkInfo || isSaving}
                {...register("bsbNumber", {
                  required: "BSB number is required",
                })}
              />
              {errors.bsbNumber && (
                <span className="text-xs text-destructive">
                  {errors.bsbNumber.message}
                </span>
              )}
            </div>

            <div className="flex flex-col gap-1.5">
              <label className="text-xs font-semibold text-foreground">
                Account Number <span className="text-destructive">*</span>
              </label>
              <Input
                placeholder="Enter account number"
                disabled={!hasWorkInfo || isSaving}
                {...register("accountNumber", {
                  required: "Account number is required",
                })}
              />
              {errors.accountNumber && (
                <span className="text-xs text-destructive">
                  {errors.accountNumber.message}
                </span>
              )}
            </div>
          </div>

          {feedback && (
            <SettingsAlert type={feedback.type} message={feedback.message} />
          )}

          <div>
            <Button type="submit" disabled={!hasWorkInfo || isSaving}>
              {isSaving && (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              )}
              {bankDetails?.exists ? "Update Details" : "Save Details"}
            </Button>
          </div>
        </form>
      </SettingsCard>

      <ConnectStripeCard isLocked={isStripeLocked} />
    </div>
  );
}

function ConnectStripeCard({ isLocked }: { isLocked: boolean }) {
  const {
    data: stripeStatus,
    isLoading,
    refetch,
  } = useGetStripeStatusQuery(undefined, { skip: isLocked });
  const [postOnboard, { isLoading: isOnboarding }] =
    usePostStripeOnboardMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const handleConnect = async () => {
    if (isLocked || isOnboarding) return;
    setFeedback(null);
    try {
      const res = await postOnboard().unwrap();
      if (res.url) {
        window.open(res.url, "_blank", "noopener,noreferrer");
      }
      setFeedback({ type: "success", message: res.message });
      void refetch();
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to initiate Stripe onboarding.",
        ),
      });
    }
  };

  if (isLoading) {
    return (
      <SettingsCard title="Stripe Payouts">
        <Skeleton className="h-44 w-full" />
      </SettingsCard>
    );
  }

  const state = stripeStatus?.state ?? "not_started";
  const disabledReason = stripeStatus?.disabledReason;
  const requirementsDue = stripeStatus?.requirementsDue ?? [];
  const isOnboarded = stripeStatus?.onboarded || state === "enabled";
  const isPending =
    state === "pending" ||
    disabledReason === "requirements.pending_verification";
  const isRejected =
    Boolean(disabledReason?.startsWith("rejected")) ||
    (state === "action_required" &&
      requirementsDue.length === 0 &&
      Boolean(disabledReason));

  return (
    <SettingsCard
      title="Stripe Payouts"
      description="Secure payout connection powered by Stripe."
    >
      <div className="flex flex-col gap-4">
        {isOnboarded ? (
          <div className="flex flex-col gap-4 rounded-lg border bg-muted/30 p-4">
            <div className="flex items-start gap-3">
              <CheckCircle2
                className="mt-0.5 size-6 shrink-0 text-success"
                aria-hidden
              />
              <div className="space-y-1">
                <p className="text-sm font-semibold text-foreground">
                  Connected to Stripe
                </p>
                <p className="text-xs text-muted-foreground">
                  Email: {stripeStatus?.email || "N/A"}
                </p>
                <p className="text-xs text-muted-foreground">
                  Date:{" "}
                  {stripeStatus?.onboardingCompletedAt
                    ? new Date(
                        stripeStatus.onboardingCompletedAt,
                      ).toLocaleDateString("en-AU")
                    : "Not available"}
                </p>
              </div>
            </div>
            <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
              <StatusPill
                label={
                  stripeStatus?.payoutsEnabled
                    ? "Payouts: Active"
                    : "Payouts: Pending"
                }
                active={Boolean(stripeStatus?.payoutsEnabled)}
              />
              <StatusPill
                label={
                  stripeStatus?.chargesEnabled
                    ? "Charges: Active"
                    : "Charges: Pending"
                }
                active={Boolean(stripeStatus?.chargesEnabled)}
              />
            </div>
          </div>
        ) : (
          <div className="flex flex-col items-center gap-3 rounded-lg border bg-muted/30 p-6 text-center">
            <div className="rounded-full bg-accent p-3 text-primary">
              {isLocked || isRejected ? (
                <Lock className="size-6" aria-hidden />
              ) : (
                <ShieldCheck className="size-6" aria-hidden />
              )}
            </div>
            <h3 className="text-sm font-semibold text-foreground">
              {isPending
                ? "Verification Pending"
                : isRejected
                  ? "Account Restricted"
                  : state === "action_required"
                    ? "Verification Needed"
                    : isLocked
                      ? "Stripe Connection Locked"
                      : "Ready to Sync"}
            </h3>
            <p className="text-xs leading-relaxed text-muted-foreground">
              {isPending
                ? "Stripe is reviewing your details. We'll notify you."
                : isRejected
                  ? "Your Stripe account has been disabled. Please contact support."
                  : state === "action_required"
                    ? "Verification required. Please complete all pending requirements to activate your account."
                    : isLocked
                      ? "Please complete your profile, bank details, and verification steps to enable Stripe connection."
                      : "Connect your institutional bank account through our secure Stripe portal. Your credentials are encrypted and never stored on our servers."}
            </p>

            {disabledReason && (
              <div className="w-full rounded-lg border border-warning/40 bg-warning/10 px-3 py-2 text-left text-xs text-warning">
                Reason: {disabledReason}
              </div>
            )}

            {requirementsDue.length > 0 && (
              <div className="w-full rounded-lg border border-warning/40 bg-warning/10 p-3 text-left text-xs text-warning">
                <p className="mb-1 font-semibold">Requirements Due:</p>
                <ul className="list-disc space-y-0.5 pl-4">
                  {requirementsDue.map((req) => (
                    <li key={req}>{req.replace(/[._]/g, " ")}</li>
                  ))}
                </ul>
              </div>
            )}

            {!isPending && !isRejected && state !== "action_required" && (
              <Button
                type="button"
                disabled={isLocked || isOnboarding}
                onClick={() => void handleConnect()}
                className="mt-1"
              >
                {isOnboarding ? (
                  <LoaderCircle className="size-4 animate-spin" aria-hidden />
                ) : null}
                Connect to Stripe
                <ArrowRight className="size-4" aria-hidden />
              </Button>
            )}
          </div>
        )}

        {feedback && (
          <SettingsAlert type={feedback.type} message={feedback.message} />
        )}
      </div>
    </SettingsCard>
  );
}

function StatusPill({ label, active }: { label: string; active: boolean }) {
  return (
    <div className="flex items-center justify-center gap-2 rounded-lg border bg-card px-3 py-2 text-xs font-medium text-foreground">
      <span
        className={cn(
          "size-2 rounded-full",
          active ? "bg-success" : "bg-warning",
        )}
      />
      <span>{label}</span>
    </div>
  );
}
