import { Button } from "@/components/ui/button";
import type { RecoverySession } from "@/hooks/use-recovery-session";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useLogoutMutation,
  useUpdatePasswordMutation,
} from "@/redux/apis/auth.api";
import { Loader2 } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { AuthErrorAlert } from "./auth-error-alert";
import { AuthField } from "./auth-field";
import { passwordFieldRules } from "./auth-validation";
import { PasswordVisibilityToggle } from "./password-visibility-toggle";

const EXPIRED_MESSAGE =
  "Your reset link has expired or is invalid. Please request a new one.";
const REAUTH_PATTERN =
  /reauthentication_needed|current_password_required|current password/i;

type NewPasswordFormValues = {
  newPassword: string;
  confirmPassword: string;
};

type NewPasswordFormProps = {
  session: RecoverySession;
  onUpdated: () => void;
  onLinkExpired: (message: string) => void;
};

/** "Set New Password" form, used with a recovery session. */
export function NewPasswordForm({
  session,
  onUpdated,
  onLinkExpired,
}: NewPasswordFormProps) {
  const [showNew, setShowNew] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [updatePassword] = useUpdatePasswordMutation();
  const [logout] = useLogoutMutation();

  const {
    register,
    handleSubmit,
    getValues,
    formState: { errors, isSubmitting },
  } = useForm<NewPasswordFormValues>({
    defaultValues: { newPassword: "", confirmPassword: "" },
  });

  const onSubmit = async ({ newPassword }: NewPasswordFormValues) => {
    setError(null);
    const result = await updatePassword({
      accessToken: session.accessToken,
      password: newPassword,
    });

    if (result.error) {
      const message = getApiErrorMessage(
        result.error,
        "Failed to update password. Please try again.",
      );
      if (REAUTH_PATTERN.test(message)) {
        void logout(session.accessToken);
        onLinkExpired(EXPIRED_MESSAGE);
        return;
      }
      setError(message);
      return;
    }

    // End the recovery session so the user signs in with the new password.
    await logout(session.accessToken);
    onUpdated();
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} noValidate className="space-y-5">
      <AuthErrorAlert message={error} />

      <AuthField
        id="new-password"
        label="New Password"
        type={showNew ? "text" : "password"}
        autoComplete="new-password"
        error={errors.newPassword?.message}
        trailing={
          <PasswordVisibilityToggle
            visible={showNew}
            onToggle={() => setShowNew((v) => !v)}
            controls="new-password"
          />
        }
        {...register("newPassword", passwordFieldRules("New Password"))}
      />

      <AuthField
        id="confirm-new-password"
        label="Confirm New Password"
        type={showConfirm ? "text" : "password"}
        autoComplete="new-password"
        error={errors.confirmPassword?.message}
        trailing={
          <PasswordVisibilityToggle
            visible={showConfirm}
            onToggle={() => setShowConfirm((v) => !v)}
            controls="confirm-new-password"
          />
        }
        {...register("confirmPassword", {
          validate: (value) => {
            if (!value) return "Please confirm your password";
            return (
              value === getValues("newPassword") || "Passwords do not match"
            );
          },
        })}
      />

      <Button
        type="submit"
        disabled={isSubmitting}
        className="h-12 w-full rounded-full text-base font-semibold"
      >
        {isSubmitting && (
          <Loader2 className="size-5 animate-spin" aria-hidden />
        )}
        Update Password
      </Button>
    </form>
  );
}
