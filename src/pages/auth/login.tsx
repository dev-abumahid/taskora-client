import { AuthCard } from "@/components/auth/auth-card";
import { AuthCardHeader } from "@/components/auth/auth-card-header";
import { AuthLayout } from "@/components/auth/auth-layout";
import { LoginForm } from "@/components/auth/login-form";
import { safeRedirectPath } from "@/lib/auth-redirect";
import { useSearchParams } from "react-router";

export default function LoginPage() {
  const [params] = useSearchParams();

  return (
    <AuthLayout>
      <AuthCard>
        <AuthCardHeader
          title="Log in"
          subtitle={
            <>
              <span className="font-semibold text-primary">Welcome back! </span>
              <span className="text-muted-foreground">
                Sign in to your account.
              </span>
            </>
          }
        />
        <LoginForm
          redirectTo={safeRedirectPath(params.get("redirectTo"))}
          initialEmail={params.get("email") ?? ""}
          initialError={params.get("error")}
        />
      </AuthCard>
    </AuthLayout>
  );
}
