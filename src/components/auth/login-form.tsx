import { Button } from "@/components/ui/button";
import { useCompleteSignIn } from "@/hooks/use-complete-sign-in";
import { useGoogleSignIn } from "@/hooks/use-google-sign-in";
import { getApiErrorMessage } from "@/lib/api-error";
import { useLoginMutation } from "@/redux/apis/auth.api";
import { PATHS } from "@/routes/paths";
import type { T_login_request } from "@/types/auth";
import { Loader2 } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { Link } from "react-router";
import { AuthErrorAlert } from "./auth-error-alert";
import { AuthField } from "./auth-field";
import { AuthOrDivider } from "./auth-or-divider";
import { GoogleSignInButton } from "./google-sign-in-button";
import { PasswordVisibilityToggle } from "./password-visibility-toggle";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

type LoginFormProps = {
  redirectTo: string | null;
  initialEmail?: string;
  /** Error passed in from the page, e.g. a failed Google sign-in. */
  initialError?: string | null;
};

export function LoginForm({
  redirectTo,
  initialEmail = "",
  initialError = null,
}: LoginFormProps) {
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState<string | null>(initialError);
  const [login] = useLoginMutation();
  const completeSignIn = useCompleteSignIn();
  const google = useGoogleSignIn();

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<T_login_request>({
    defaultValues: { email: initialEmail, password: "" },
  });

  const onSubmit = async (values: T_login_request) => {
    setError(null);
    const result = await login({
      email: values.email.trim(),
      password: values.password,
    });
    if (result.error) {
      setError(
        getApiErrorMessage(result.error, "Login failed. Please try again."),
      );
      return;
    }
    setError(await completeSignIn(result.data, { redirectTo }));
  };

  const signupLink = redirectTo
    ? `${PATHS.signup}?${new URLSearchParams({ redirectTo })}`
    : PATHS.signup;
  const isBusy = isSubmitting || google.isRedirecting;

  return (
    <form onSubmit={handleSubmit(onSubmit)} noValidate className="space-y-5">
      <AuthErrorAlert message={error} />

      <AuthField
        id="login-email"
        label="Your email"
        type="email"
        autoComplete="email"
        error={errors.email?.message}
        {...register("email", {
          required: "Email is required",
          pattern: { value: EMAIL_PATTERN, message: "Enter a valid email" },
        })}
      />

      <div className="space-y-2">
        <AuthField
          id="login-password"
          label="Password"
          type={showPassword ? "text" : "password"}
          autoComplete="current-password"
          error={errors.password?.message}
          trailing={
            <PasswordVisibilityToggle
              visible={showPassword}
              onToggle={() => setShowPassword((v) => !v)}
              controls="login-password"
            />
          }
          {...register("password", { required: "Password is required" })}
        />
        <div className="text-right">
          <Link
            to={PATHS.forgotPassword}
            className="text-sm font-medium text-brand-orange hover:underline"
          >
            Forget your password?
          </Link>
        </div>
      </div>

      <Button
        type="submit"
        disabled={isBusy}
        className="h-12 w-full rounded-full text-base font-semibold"
      >
        {isSubmitting && (
          <Loader2 className="size-5 animate-spin" aria-hidden />
        )}
        Sign in
      </Button>

      <p className="text-center text-sm text-muted-foreground">
        Don&apos;t have an account?{" "}
        <Link
          to={signupLink}
          className="font-semibold text-brand-orange hover:underline"
        >
          Create One
        </Link>
      </p>

      <AuthOrDivider />

      <GoogleSignInButton
        onClick={() => google.start({ redirectTo })}
        isLoading={google.isRedirecting}
        disabled={isSubmitting}
      />
    </form>
  );
}
