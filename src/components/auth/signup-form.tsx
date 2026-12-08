import { Button } from "@/components/ui/button";
import { useCompleteSignIn } from "@/hooks/use-complete-sign-in";
import { useGoogleSignIn } from "@/hooks/use-google-sign-in";
import { useReferralCheck } from "@/hooks/use-referral-check";
import { getApiErrorMessage } from "@/lib/api-error";
import { useSignupMutation } from "@/redux/apis/auth.api";
import { PATHS } from "@/routes/paths";
import { Loader2 } from "lucide-react";
import { useEffect, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { Link } from "react-router";
import { AuthCardHeader } from "./auth-card-header";
import { AuthErrorAlert } from "./auth-error-alert";
import { AuthField } from "./auth-field";
import { AuthOrDivider } from "./auth-or-divider";
import { emailRules, nameRules, passwordRules } from "./auth-validation";
import { GoogleSignInButton } from "./google-sign-in-button";
import { PasswordVisibilityToggle } from "./password-visibility-toggle";
import { RoleSelector, type SignupRole } from "./role-selector";
import { TermsCheckbox } from "./terms-checkbox";

const TERMS_MESSAGE = "Please agree to the Terms and Privacy Policy.";
const EMAIL_TAKEN_MESSAGE = "Email already registered. Please sign in.";

type SignupFormValues = {
  role: SignupRole;
  firstName: string;
  lastName: string;
  email: string;
  password: string;
  confirmPassword: string;
  agreeToTerms: boolean;
};

type SignupFormProps = {
  redirectTo: string | null;
  initialRole: SignupRole;
  referralCode: string | null;
  /** Called when the account must be confirmed by email first. */
  onNeedsConfirmation: (email: string) => void;
};

export function SignupForm({
  redirectTo,
  initialRole,
  referralCode,
  onNeedsConfirmation,
}: SignupFormProps) {
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [signup] = useSignupMutation();
  const completeSignIn = useCompleteSignIn();
  const google = useGoogleSignIn();
  const referral = useReferralCheck();

  const {
    register,
    control,
    handleSubmit,
    setValue,
    trigger,
    getValues,
    formState: { errors, isSubmitting },
  } = useForm<SignupFormValues>({
    defaultValues: {
      role: initialRole,
      firstName: "",
      lastName: "",
      email: "",
      password: "",
      confirmPassword: "",
      agreeToTerms: false,
    },
  });

  const [role, agreed, email] = useWatch({
    control,
    name: ["role", "agreeToTerms", "email"],
  });

  // A referral link picks the role its program is for (seeker if invalid).
  const { lookup } = referral;
  useEffect(() => {
    if (!referralCode) return;
    void lookup(referralCode).then((result) =>
      setValue("role", result?.program === "provider" ? "provider" : "seeker"),
    );
    // Run once for the code in the link.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [referralCode]);

  const checkReferral = async (selectedRole: SignupRole) => {
    if (!referralCode) return true;
    const referralError = await referral.checkForRole(
      referralCode,
      selectedRole,
    );
    setError(referralError);
    return !referralError;
  };

  const onSubmit = async (values: SignupFormValues) => {
    setError(null);
    if (!(await checkReferral(values.role))) return;

    const firstName = values.firstName.trim();
    const lastName = values.lastName.trim();
    const trimmedEmail = values.email.trim();
    const result = await signup({
      email: trimmedEmail,
      password: values.password,
      redirectTo: `${window.location.origin}${PATHS.authCallback}`,
      data: {
        first_name: firstName,
        last_name: lastName,
        full_name: `${firstName} ${lastName}`.trim(),
        role: values.role,
        ...(referralCode
          ? { referral_code: referralCode, referral_source: "link" }
          : {}),
        ...(redirectTo ? { pending_redirect_to: redirectTo } : {}),
      },
    });

    if (result.error) {
      const message = getApiErrorMessage(
        result.error,
        "Sign up failed. Please try again.",
      );
      setError(
        /already (registered|exists)/i.test(message)
          ? EMAIL_TAKEN_MESSAGE
          : message,
      );
      return;
    }

    const data = result.data;
    if ("access_token" in data) {
      // Email confirmation is off: the account is ready.
      setError(await completeSignIn(data, { redirectTo }));
    } else if (data.identities?.length === 0) {
      // Supabase hides existing emails behind a "success" with no identities.
      setError(EMAIL_TAKEN_MESSAGE);
    } else {
      onNeedsConfirmation(trimmedEmail);
    }
  };

  const onGoogle = async () => {
    setError(null);
    if (!(await trigger("agreeToTerms"))) return;
    const selectedRole = getValues("role");
    if (!(await checkReferral(selectedRole))) return;
    google.start({
      redirectTo,
      role: selectedRole,
      referralCode: referralCode ?? undefined,
    });
  };

  const loginParams = new URLSearchParams();
  if (email.trim()) loginParams.set("email", email.trim());
  if (redirectTo) loginParams.set("redirectTo", redirectTo);
  const loginLink = loginParams.size
    ? `${PATHS.login}?${loginParams}`
    : PATHS.login;
  const isBusy = isSubmitting || google.isRedirecting || referral.isChecking;

  return (
    <>
      <AuthCardHeader
        title="Create Account"
        subtitle={
          <span className="text-muted-foreground">
            {role === "seeker"
              ? "Join and start connecting today."
              : "Join and start offering your services."}
          </span>
        }
      />

      <form onSubmit={handleSubmit(onSubmit)} noValidate className="space-y-5">
        <Controller
          control={control}
          name="role"
          render={({ field }) => (
            <RoleSelector value={field.value} onChange={field.onChange} />
          )}
        />

        <div className="grid gap-5 sm:grid-cols-2 sm:gap-4">
          <AuthField
            id="signup-first-name"
            label="First Name"
            autoComplete="given-name"
            error={errors.firstName?.message}
            {...register("firstName", nameRules("First name"))}
          />
          <AuthField
            id="signup-last-name"
            label="Last Name"
            autoComplete="family-name"
            error={errors.lastName?.message}
            {...register("lastName", nameRules("Last name"))}
          />
        </div>

        <AuthField
          id="signup-email"
          label="Your email"
          type="email"
          autoComplete="email"
          error={errors.email?.message}
          {...register("email", emailRules)}
        />

        <AuthField
          id="signup-password"
          label="Password"
          type={showPassword ? "text" : "password"}
          autoComplete="new-password"
          error={errors.password?.message}
          trailing={
            <PasswordVisibilityToggle
              visible={showPassword}
              onToggle={() => setShowPassword((v) => !v)}
              controls="signup-password"
            />
          }
          {...register("password", passwordRules)}
        />

        <AuthField
          id="signup-confirm-password"
          label="Confirm Password"
          type={showConfirm ? "text" : "password"}
          autoComplete="new-password"
          error={errors.confirmPassword?.message}
          trailing={
            <PasswordVisibilityToggle
              visible={showConfirm}
              onToggle={() => setShowConfirm((v) => !v)}
              controls="signup-confirm-password"
            />
          }
          {...register("confirmPassword", {
            validate: (value) =>
              value === getValues("password") || "Passwords do not match",
          })}
        />

        <TermsCheckbox
          error={errors.agreeToTerms?.message}
          {...register("agreeToTerms", { required: TERMS_MESSAGE })}
        />

        <AuthErrorAlert message={error} />

        <Button
          type="submit"
          disabled={!agreed || isBusy}
          className="h-12 w-full rounded-full text-base font-semibold"
        >
          {isSubmitting && (
            <Loader2 className="size-5 animate-spin" aria-hidden />
          )}
          Create
        </Button>

        <p className="text-center text-sm text-muted-foreground">
          Already have an account?{" "}
          <Link
            to={loginLink}
            className="font-semibold text-brand-orange hover:underline"
          >
            Sign in
          </Link>
        </p>

        <AuthOrDivider />

        <GoogleSignInButton
          onClick={() => void onGoogle()}
          isLoading={google.isRedirecting}
          disabled={isSubmitting}
        />
      </form>
    </>
  );
}
