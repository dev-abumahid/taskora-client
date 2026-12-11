import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useForgotPasswordMutation } from "@/redux/apis/auth.api";
import { PATHS } from "@/routes/paths";
import { Loader2 } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { Link } from "react-router";
import { AuthErrorAlert } from "./auth-error-alert";
import { AuthField } from "./auth-field";
import { emailRules } from "./auth-validation";

type ForgotPasswordFormValues = {
  email: string;
};

type ForgotPasswordFormProps = {
  initialEmail?: string;
  /** Called with the address the reset link was sent to. */
  onSent: (email: string) => void;
};

/** Email field that sends a password reset link. */
export function ForgotPasswordForm({
  initialEmail = "",
  onSent,
}: ForgotPasswordFormProps) {
  const [error, setError] = useState<string | null>(null);
  const [forgotPassword] = useForgotPasswordMutation();

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<ForgotPasswordFormValues>({
    defaultValues: { email: initialEmail },
  });

  const onSubmit = async ({ email }: ForgotPasswordFormValues) => {
    setError(null);
    const trimmed = email.trim();
    const result = await forgotPassword({
      email: trimmed,
      redirectTo: `${window.location.origin}${PATHS.resetPassword}`,
    });
    if (result.error) {
      setError(
        getApiErrorMessage(
          result.error,
          "Failed to send reset link. Please try again.",
        ),
      );
      return;
    }
    onSent(trimmed);
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} noValidate className="space-y-5">
      <AuthErrorAlert message={error} />

      <AuthField
        id="forgot-password-email"
        label="Email"
        type="email"
        autoComplete="email"
        error={errors.email?.message}
        {...register("email", emailRules)}
      />

      <Button
        type="submit"
        disabled={isSubmitting}
        className="h-12 w-full rounded-full text-base font-semibold"
      >
        {isSubmitting && (
          <Loader2 className="size-5 animate-spin" aria-hidden />
        )}
        Send Reset Link
      </Button>

      <p className="text-center text-sm text-muted-foreground">
        Already have an account?{" "}
        <Link
          to={PATHS.login}
          className="font-semibold text-brand-orange hover:underline"
        >
          Sign in
        </Link>
      </p>
    </form>
  );
}
