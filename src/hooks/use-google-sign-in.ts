import { pendingAuth, type PendingAuth } from "@/lib/auth-redirect";
import { googleSignInUrl } from "@/redux/supabaseAuthQuery";
import { PATHS } from "@/routes/paths";
import { useState } from "react";

/**
 * Sends the browser to Google (via Supabase). Google returns to
 * /auth/callback, which finishes the sign-in with the saved context.
 */
export function useGoogleSignIn() {
  const [isRedirecting, setIsRedirecting] = useState(false);

  const start = (context: PendingAuth) => {
    setIsRedirecting(true);
    pendingAuth.save(context);
    window.location.assign(
      googleSignInUrl(`${window.location.origin}${PATHS.authCallback}`),
    );
  };

  return { start, isRedirecting };
}
