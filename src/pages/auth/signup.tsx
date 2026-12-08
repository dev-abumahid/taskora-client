import { AuthCard } from "@/components/auth/auth-card";
import { AuthLayout } from "@/components/auth/auth-layout";
import { CheckEmailNotice } from "@/components/auth/check-email-notice";
import { SignupForm } from "@/components/auth/signup-form";
import { safeRedirectPath } from "@/lib/auth-redirect";
import { useState } from "react";
import { useSearchParams } from "react-router";

export default function SignupPage() {
  const [params] = useSearchParams();
  const [confirmEmail, setConfirmEmail] = useState<string | null>(null);
  const referralCode =
    (params.get("ref") ?? params.get("referralCode"))?.trim() || null;

  return (
    <AuthLayout>
      <AuthCard>
        {confirmEmail ? (
          <CheckEmailNotice email={confirmEmail} />
        ) : (
          <SignupForm
            redirectTo={safeRedirectPath(params.get("redirectTo"))}
            initialRole={
              params.get("role") === "provider" ? "provider" : "seeker"
            }
            referralCode={referralCode}
            onNeedsConfirmation={setConfirmEmail}
          />
        )}
      </AuthCard>
    </AuthLayout>
  );
}
