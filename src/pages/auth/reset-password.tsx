import { AuthCard } from "@/components/auth/auth-card";
import { AuthCardHeader } from "@/components/auth/auth-card-header";
import { AuthLayout } from "@/components/auth/auth-layout";
import { NewPasswordForm } from "@/components/auth/new-password-form";
import { ResetLinkStatus } from "@/components/auth/reset-link-status";
import { useRecoverySession } from "@/hooks/use-recovery-session";
import { useState } from "react";

/** Landing page of the password reset email link: set a new password. */
export default function ResetPasswordPage() {
  const { state, expire } = useRecoverySession();
  const [updated, setUpdated] = useState(false);

  const renderBody = () => {
    if (state.status !== "ready") return <ResetLinkStatus {...state} />;
    if (updated) {
      return <ResetLinkStatus status="updated" email={state.session.email} />;
    }
    return (
      <NewPasswordForm
        session={state.session}
        onUpdated={() => setUpdated(true)}
        onLinkExpired={expire}
      />
    );
  };

  return (
    <AuthLayout>
      <AuthCard>
        <AuthCardHeader
          title="Set New Password"
          subtitle={
            <span className="text-muted-foreground">
              Choose a strong password for your account.
            </span>
          }
        />
        {renderBody()}
      </AuthCard>
    </AuthLayout>
  );
}
