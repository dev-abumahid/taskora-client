import { PATHS } from "@/routes/paths";
import type { ComponentProps } from "react";
import { Link } from "react-router";

type TermsCheckboxProps = ComponentProps<"input"> & {
  error?: string;
};

/** "I agree to the Terms of use and Privacy Policy" checkbox. */
export function TermsCheckbox({ error, ...inputProps }: TermsCheckboxProps) {
  return (
    <div className="space-y-1">
      <label className="flex items-start gap-3 text-sm text-muted-foreground">
        <input
          type="checkbox"
          aria-invalid={Boolean(error)}
          aria-describedby={error ? "terms-error" : undefined}
          className="mt-0.5 size-4 shrink-0 cursor-pointer rounded accent-brand-orange"
          {...inputProps}
        />
        <span>
          I agree to the{" "}
          <Link
            to={PATHS.termsOfService}
            target="_blank"
            className="font-medium text-brand-orange underline underline-offset-2"
          >
            Terms of use
          </Link>{" "}
          and{" "}
          <Link
            to={PATHS.privacyPolicy}
            target="_blank"
            className="font-medium text-brand-orange underline underline-offset-2"
          >
            Privacy Policy
          </Link>
        </span>
      </label>
      {error && (
        <p id="terms-error" className="text-xs text-destructive">
          {error}
        </p>
      )}
    </div>
  );
}
