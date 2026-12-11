import { AuthCard } from "@/components/auth/auth-card";
import { AuthCardHeader } from "@/components/auth/auth-card-header";
import { AuthLayout } from "@/components/auth/auth-layout";
import { ForgotPasswordForm } from "@/components/auth/forgot-password-form";
import { ResetEmailSentNotice } from "@/components/auth/reset-email-sent-notice";
import { useState } from "react";

export default function ForgotPasswordPage() {
  const [email, setEmail] = useState("");
  const [sent, setSent] = useState(false);

  return (
    <AuthLayout>
      <AuthCard>
        <AuthCardHeader
          title="Reset Password"
          subtitle={
            <span className="text-muted-foreground">
              Enter your email and we&apos;ll send you a reset link.
            </span>
          }
        />
        {sent ? (
          <ResetEmailSentNotice
            email={email}
            onTryAnotherEmail={() => {
              setEmail("");
              setSent(false);
            }}
          />
        ) : (
          <ForgotPasswordForm
            initialEmail={email}
            onSent={(sentTo) => {
              setEmail(sentTo);
              setSent(true);
            }}
          />
        )}
      </AuthCard>
    </AuthLayout>
  );
}
