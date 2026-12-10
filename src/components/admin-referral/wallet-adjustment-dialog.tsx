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
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { formatMoney } from "@/lib/format";
import { useAdjustWalletMutation } from "@/redux/apis/admin-referral.api";
import type { T_adjustable_user } from "@/types/admin-referral";
import { LoaderCircle, Minus, Plus } from "lucide-react";
import { FormProvider, useForm, useWatch } from "react-hook-form";
import { ChoiceCards } from "./choice-cards";
import { RecipientPicker } from "./recipient-picker";
import {
  BUCKET_CHOICES,
  DIRECTION_CHOICES,
  toWalletAdjustment,
  walletFormDefaults,
  type WalletFormValues,
} from "./wallet-adjustment-values";
import { WalletAmountField } from "./wallet-amount-field";
import { WalletFormSection } from "./wallet-form-section";
import { WalletSummary } from "./wallet-summary";

/** `null` closed; `{user: null}` lets the admin pick the recipient. */
export type T_wallet_dialog_target = { user: T_adjustable_user | null };

type WalletAdjustmentDialogProps = {
  target: T_wallet_dialog_target | null;
  onClose: () => void;
  onDone: (message: string) => void;
};

/** Manual credit or debit of a provider / seeker reward wallet. */
export function WalletAdjustmentDialog({
  target,
  onClose,
  onDone,
}: WalletAdjustmentDialogProps) {
  const [adjustWallet, { isLoading, error, reset: resetRequest }] =
    useAdjustWalletMutation();

  const close = () => {
    if (isLoading) return;
    resetRequest();
    onClose();
  };

  return (
    <Dialog open={target !== null} onOpenChange={(open) => !open && close()}>
      <DialogContent className="max-h-[92dvh] overflow-y-auto sm:max-w-xl">
        <DialogHeader>
          <DialogTitle>Manual Wallet Adjustment</DialogTitle>
          <DialogDescription>
            Credit or debit user reward balance buckets with an audit trail.
          </DialogDescription>
        </DialogHeader>
        {target && (
          <WalletAdjustmentForm
            user={target.user}
            isSaving={isLoading}
            errorMessage={
              error
                ? getApiErrorMessage(error, "Wallet adjustment failed.")
                : null
            }
            onSubmit={async (values) => {
              const body = toWalletAdjustment(values);
              const result = await adjustWallet(body);
              if ("error" in result) return;
              onDone(
                `Successfully ${body.direction === "credit" ? "credited (+)" : "debited (-)"} ${formatMoney(body.amount, "AUD")} to ${values.user.name}'s ${body.balanceBucket} bucket (${body.walletType}).`,
              );
              close();
            }}
          />
        )}
      </DialogContent>
    </Dialog>
  );
}

type WalletAdjustmentFormProps = {
  user: T_adjustable_user | null;
  isSaving: boolean;
  errorMessage: string | null;
  onSubmit: (
    values: WalletFormValues & { user: T_adjustable_user },
  ) => Promise<void>;
};

/** Mounted per opening, so every adjustment starts from a clean form. */
function WalletAdjustmentForm({
  user,
  isSaving,
  errorMessage,
  onSubmit,
}: WalletAdjustmentFormProps) {
  const form = useForm<WalletFormValues>({
    defaultValues: walletFormDefaults(user),
  });
  const {
    control,
    register,
    handleSubmit,
    formState: { errors },
  } = form;
  const direction = useWatch({ control, name: "direction" });

  const submit = handleSubmit(async (values) => {
    if (values.user) await onSubmit({ ...values, user: values.user });
  });

  return (
    <FormProvider {...form}>
      <form onSubmit={submit} noValidate className="space-y-6">
        <WalletFormSection
          title="1. Recipient Selection"
          description="Select whether you are adjusting a Service Provider or Seeker wallet."
        >
          <RecipientPicker />
        </WalletFormSection>

        <WalletFormSection
          title="2. Adjustment Details"
          description="Select transaction direction and target ledger balance bucket."
        >
          <ChoiceCards
            legend="Direction"
            choices={DIRECTION_CHOICES}
            registration={register("direction")}
            className="grid-cols-2 sm:grid-cols-2"
          />
          <ChoiceCards
            legend="Target Balance Bucket"
            choices={BUCKET_CHOICES}
            registration={register("balanceBucket")}
          />
        </WalletFormSection>

        <WalletFormSection
          title="3. Adjustment Amount"
          description="Specify amount in AUD and use quick chips if needed."
        >
          <WalletAmountField />
        </WalletFormSection>

        <WalletFormSection
          title="4. Administrative Audit Note *"
          description="Provide a mandatory justification note logged into the audit ledger."
        >
          <Textarea
            rows={3}
            aria-label="Administrative audit note"
            placeholder="e.g. Promotional loyalty bonus credit, dispute resolution compensation, manual correction..."
            aria-invalid={Boolean(errors.reason)}
            {...register("reason", {
              validate: (value) => {
                const text = value.trim();
                if (!text)
                  return "Reason is required for administrative audit records";
                if (text.length < 5)
                  return "Please provide a more descriptive reason (min 5 characters)";
                return true;
              },
            })}
          />
          {errors.reason && (
            <p role="alert" className="text-xs text-destructive">
              {errors.reason.message}
            </p>
          )}
        </WalletFormSection>

        <WalletSummary />

        {errorMessage && (
          <div
            role="alert"
            className="rounded-lg border border-destructive/30 bg-destructive/10 px-3 py-2 text-sm text-destructive"
          >
            <p className="font-semibold">Wallet Adjustment Failed</p>
            <p className="whitespace-pre-line">{errorMessage}</p>
          </div>
        )}

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline" disabled={isSaving}>
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="submit"
            variant={direction === "credit" ? "default" : "destructive"}
            disabled={isSaving}
          >
            {isSaving ? (
              <LoaderCircle className="animate-spin" aria-hidden />
            ) : direction === "credit" ? (
              <Plus aria-hidden />
            ) : (
              <Minus aria-hidden />
            )}
            {direction === "credit" ? "Credit Wallet" : "Debit Wallet"}
          </Button>
        </DialogFooter>
      </form>
    </FormProvider>
  );
}
