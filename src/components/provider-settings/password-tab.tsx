import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { getApiErrorMessage } from "@/lib/api-error";
import { useChangePasswordMutation } from "@/redux/apis/provider-settings.api";
import { useAppSelector } from "@/redux/hooks";
import { Eye, EyeOff, LoaderCircle, ShieldCheck } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { cn } from "cn";
import { SettingsAlert, SettingsCard } from "./settings-card";

type PasswordFormValues = {
  currentPassword: string;
  newPassword: string;
  confirmPassword: string;
};

const PASSWORD_REGEX = /^(?=.*[A-Za-z])(?=.*\d).{8,}$/;

/** Show/hide button inside a password input, with a 32px touch target. */
const VISIBILITY_TOGGLE =
  "absolute top-1/2 right-1 flex size-8 -translate-y-1/2 items-center justify-center rounded-md text-muted-foreground hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none";

/** Password & Security tab; two columns from `lg` unless `singleColumn`. */
export function PasswordTab({ singleColumn = false }: { singleColumn?: boolean }) {
  const email = useAppSelector((s) => s.auth.email);
  const [changePassword, { isLoading }] = useChangePasswordMutation();

  const [showCurrent, setShowCurrent] = useState(false);
  const [showNew, setShowNew] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const {
    register,
    handleSubmit,
    watch,
    reset,
    formState: { errors },
  } = useForm<PasswordFormValues>({
    defaultValues: {
      currentPassword: "",
      newPassword: "",
      confirmPassword: "",
    },
  });

  const newPasswordValue = watch("newPassword");

  const onSubmit = async (values: PasswordFormValues) => {
    setFeedback(null);
    try {
      await changePassword({
        email,
        currentPassword: values.currentPassword || undefined,
        newPassword: values.newPassword,
      }).unwrap();
      reset();
      setFeedback({
        type: "success",
        message: "Password updated successfully.",
      });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to update password.",
        ),
      });
    }
  };

  return (
    <div
      className={cn(
        "grid grid-cols-1 items-start gap-6",
        !singleColumn && "lg:grid-cols-2",
      )}
    >
      <SettingsCard
        title="Password & Security"
        description="Update your account password."
      >
        <form
          noValidate
          onSubmit={handleSubmit(onSubmit)}
          className="flex flex-col gap-4"
        >
          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              Current Password
            </label>
            <div className="relative">
              <Input
                type={showCurrent ? "text" : "password"}
                placeholder="Enter current password"
                disabled={isLoading}
                className="pr-10"
                {...register("currentPassword")}
              />
              <button
                type="button"
                onClick={() => setShowCurrent((v) => !v)}
                aria-label={showCurrent ? "Hide password" : "Show password"}
                className={VISIBILITY_TOGGLE}
              >
                {showCurrent ? (
                  <Eye className="size-4" aria-hidden />
                ) : (
                  <EyeOff className="size-4" aria-hidden />
                )}
              </button>
            </div>
          </div>

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              New Password <span className="text-destructive">*</span>
            </label>
            <div className="relative">
              <Input
                type={showNew ? "text" : "password"}
                placeholder="Enter new password"
                disabled={isLoading}
                className="pr-10"
                {...register("newPassword", {
                  required: "New password is required",
                  validate: (value) =>
                    PASSWORD_REGEX.test(value) ||
                    "At least 8 characters with letters and numbers.",
                })}
              />
              <button
                type="button"
                onClick={() => setShowNew((v) => !v)}
                aria-label={showNew ? "Hide password" : "Show password"}
                className={VISIBILITY_TOGGLE}
              >
                {showNew ? (
                  <Eye className="size-4" aria-hidden />
                ) : (
                  <EyeOff className="size-4" aria-hidden />
                )}
              </button>
            </div>
            {errors.newPassword && (
              <span className="text-xs text-destructive">
                {errors.newPassword.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              Confirm New Password <span className="text-destructive">*</span>
            </label>
            <div className="relative">
              <Input
                type={showConfirm ? "text" : "password"}
                placeholder="Re-enter new password"
                disabled={isLoading}
                className="pr-10"
                {...register("confirmPassword", {
                  required: "Please confirm your new password",
                  validate: (value) =>
                    value === newPasswordValue || "Passwords do not match.",
                })}
              />
              <button
                type="button"
                onClick={() => setShowConfirm((v) => !v)}
                aria-label={showConfirm ? "Hide password" : "Show password"}
                className={VISIBILITY_TOGGLE}
              >
                {showConfirm ? (
                  <Eye className="size-4" aria-hidden />
                ) : (
                  <EyeOff className="size-4" aria-hidden />
                )}
              </button>
            </div>
            {errors.confirmPassword && (
              <span className="text-xs text-destructive">
                {errors.confirmPassword.message}
              </span>
            )}
          </div>

          {feedback && (
            <SettingsAlert type={feedback.type} message={feedback.message} />
          )}

          <div>
            <Button type="submit" disabled={isLoading}>
              {isLoading && (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              )}
              Update Password
            </Button>
          </div>
        </form>
      </SettingsCard>

      <SettingsCard
        title="Password Requirements"
        description="Guidelines to keep your account secure."
      >
        <div className="flex flex-col gap-4 text-sm text-muted-foreground">
          <div className="flex items-start gap-3 rounded-lg border bg-muted/40 p-4">
            <ShieldCheck
              className="mt-0.5 size-5 shrink-0 text-primary"
              aria-hidden
            />
            <p className="text-xs leading-relaxed">
              If you signed in with Google and have not set a password yet,
              leave Current Password blank to set one.
            </p>
          </div>
          <ul className="list-disc space-y-2 pl-5 text-xs">
            <li>Minimum 8 characters long.</li>
            <li>Combination of letters and numbers.</li>
            <li>Include at least one special character for stronger security.</li>
          </ul>
        </div>
      </SettingsCard>
    </div>
  );
}
