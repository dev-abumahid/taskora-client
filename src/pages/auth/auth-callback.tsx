import { AuthCard } from "@/components/auth/auth-card";
import { AuthLayout } from "@/components/auth/auth-layout";
import { useCompleteSignIn } from "@/hooks/use-complete-sign-in";
import { getApiErrorMessage } from "@/lib/api-error";
import { pendingAuth } from "@/lib/auth-redirect";
import { useGetSupabaseUserMutation } from "@/redux/apis/auth.api";
import { PATHS } from "@/routes/paths";
import { Loader2 } from "lucide-react";
import { useEffect, useRef } from "react";
import { useNavigate } from "react-router";

/**
 * Google sign-in and the sign-up confirmation email return here with the
 * session tokens in the URL hash.
 */
export default function AuthCallbackPage() {
  const navigate = useNavigate();
  const [getUser] = useGetSupabaseUserMutation();
  const completeSignIn = useCompleteSignIn();
  const started = useRef(false);

  useEffect(() => {
    // Runs once (StrictMode mounts effects twice in development).
    if (started.current) return;
    started.current = true;

    const hash = new URLSearchParams(window.location.hash.slice(1));
    const query = new URLSearchParams(window.location.search);
    const context = pendingAuth.take();

    const backToLogin = (message: string) =>
      navigate(`${PATHS.login}?${new URLSearchParams({ error: message })}`, {
        replace: true,
      });

    const accessToken = hash.get("access_token");
    if (!accessToken) {
      backToLogin(
        hash.get("error_description") ??
          query.get("error_description") ??
          "Google sign-in was cancelled or failed.",
      );
      return;
    }

    void (async () => {
      const user = await getUser(accessToken);
      if (user.error) {
        backToLogin(getApiErrorMessage(user.error, "Google sign-in failed."));
        return;
      }
      const error = await completeSignIn(
        {
          access_token: accessToken,
          refresh_token: hash.get("refresh_token") ?? "",
          expires_in: Number(hash.get("expires_in") ?? 3600),
          expires_at: Number(hash.get("expires_at")) || undefined,
          token_type: hash.get("token_type") ?? "bearer",
          user: user.data,
        },
        context,
      );
      if (error) backToLogin(error);
    })();
  }, [completeSignIn, getUser, navigate]);

  return (
    <AuthLayout>
      <AuthCard className="flex flex-col items-center gap-3 text-center">
        <Loader2 className="size-8 animate-spin text-primary" aria-hidden />
        <p className="text-sm text-muted-foreground">Signing you in…</p>
      </AuthCard>
    </AuthLayout>
  );
}
