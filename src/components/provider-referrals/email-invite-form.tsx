import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useSendReferralInviteMutation } from "@/redux/apis/wallet.api";
import {
  CircleAlert,
  CircleCheck,
  Info,
  LoaderCircle,
  Mail,
  Send,
} from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";

type InviteValues = { email: string; message: string };

const EMAIL_PATTERN = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

/** "Invite via email": POST /referrals/invite with an optional note. */
export function EmailInviteForm() {
  const [sendInvite, { isLoading }] = useSendReferralInviteMutation();
  const [result, setResult] = useState<{ ok: boolean; text: string } | null>(
    null,
  );
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<InviteValues>({ defaultValues: { email: "", message: "" } });

  const onSubmit = handleSubmit(async ({ email, message }) => {
    setResult(null);
    const note = message.trim();
    try {
      const text = await sendInvite({
        email: email.trim(),
        ...(note && { message: note }),
      }).unwrap();
      reset();
      setResult({ ok: true, text });
    } catch (error) {
      setResult({
        ok: false,
        text: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to send referral invitation.",
        ),
      });
    }
  });

  return (
    <form
      noValidate
      onSubmit={onSubmit}
      className="flex flex-col gap-4 rounded-xl border bg-card p-4 sm:p-5"
    >
      <div className="flex flex-col gap-1">
        <h2 className="flex items-center gap-2 text-sm font-bold tracking-wide text-foreground">
          <Mail className="size-5 text-brand-orange" aria-hidden />
          INVITE VIA EMAIL
        </h2>
        <p className="text-sm text-muted-foreground">
          Send a personalized invitation directly to your friend's inbox
        </p>
      </div>

      <div className="flex flex-col gap-1.5">
        <label htmlFor="invite-email" className="sr-only">
          Friend's email
        </label>
        <Input
          id="invite-email"
          type="email"
          autoComplete="off"
          placeholder="friend@example.com"
          disabled={isLoading}
          aria-invalid={Boolean(errors.email)}
          aria-describedby={errors.email ? "invite-email-error" : undefined}
          {...register("email", {
            setValueAs: (value: string) => value.trim(),
            required: "Please enter your friend's email",
            pattern: {
              value: EMAIL_PATTERN,
              message: "Please enter a valid email address",
            },
            onChange: () => setResult(null),
          })}
        />
        {errors.email && (
          <p id="invite-email-error" className="text-xs text-destructive">
            {errors.email.message}
          </p>
        )}
      </div>

      <div className="flex flex-col gap-1.5">
        <label htmlFor="invite-message" className="sr-only">
          Personal note (optional)
        </label>
        <Textarea
          id="invite-message"
          rows={3}
          placeholder="Write a personal note (optional)..."
          disabled={isLoading}
          {...register("message")}
        />
      </div>

      <p className="flex items-start gap-2 text-xs text-muted-foreground">
        <Info className="mt-0.5 size-3.5 shrink-0 text-primary" aria-hidden />
        Your referral link will be included automatically — no need to add it
        manually. Please complete your profile before sending an email.
      </p>

      {result && (
        <p
          role={result.ok ? "status" : "alert"}
          className={
            result.ok
              ? "flex items-start gap-2 rounded-lg bg-success/10 p-3 text-sm text-success"
              : "flex items-start gap-2 rounded-lg bg-destructive/10 p-3 text-sm text-destructive"
          }
        >
          {result.ok ? (
            <CircleCheck className="mt-0.5 size-4 shrink-0" aria-hidden />
          ) : (
            <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
          )}
          {result.text}
        </p>
      )}

      <Button type="submit" className="h-11" disabled={isLoading}>
        {isLoading ? (
          <LoaderCircle className="animate-spin" data-icon="inline-start" />
        ) : (
          <Send data-icon="inline-start" />
        )}
        {isLoading ? "Sending..." : "Send Invitation"}
      </Button>
    </form>
  );
}
