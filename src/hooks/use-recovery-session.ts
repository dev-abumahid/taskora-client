import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetSupabaseUserMutation,
  useVerifyOtpMutation,
} from "@/redux/apis/auth.api";
import type { T_verify_otp_request } from "@/types/auth";
import { useCallback, useEffect, useRef, useState } from "react";

const INVALID_LINK = "Invalid or expired reset link.";

export type RecoverySession = {
  accessToken: string;
  email: string;
};

export type RecoveryState =
  | { status: "verifying" }
  | { status: "ready"; session: RecoverySession }
  | { status: "error"; message: string };

function otpType(value: string | null): T_verify_otp_request["type"] {
  return value === "signup" || value === "magiclink" ? value : "recovery";
}

/**
 * Turns the password reset email link into a recovery session, like the
 * Flutter page: tokens in the URL hash (Supabase redirect) are checked
 * against Supabase, and a `token_hash` in the query is verified as an OTP.
 */
export function useRecoverySession() {
  const [state, setState] = useState<RecoveryState>({ status: "verifying" });
  const [getUser] = useGetSupabaseUserMutation();
  const [verifyOtp] = useVerifyOtpMutation();
  const started = useRef(false);

  useEffect(() => {
    // Runs once (StrictMode mounts effects twice in development).
    if (started.current) return;
    started.current = true;

    const hash = new URLSearchParams(window.location.hash.slice(1));
    const query = new URLSearchParams(window.location.search);
    // Keep the one-time tokens out of the address bar and history.
    window.history.replaceState(null, "", window.location.pathname);

    const fail = (message: string) => setState({ status: "error", message });
    const linkError =
      hash.get("error_description") ?? query.get("error_description");
    if (linkError) {
      fail(linkError);
      return;
    }

    void (async () => {
      const accessToken = hash.get("access_token");
      if (accessToken) {
        const user = await getUser(accessToken);
        if (user.error) {
          fail(getApiErrorMessage(user.error, INVALID_LINK));
          return;
        }
        setState({
          status: "ready",
          session: { accessToken, email: user.data.email ?? "" },
        });
        return;
      }

      const tokenHash = query.get("token_hash");
      if (tokenHash) {
        const result = await verifyOtp({
          token_hash: tokenHash,
          type: otpType(query.get("type")),
        });
        if (result.error) {
          fail(getApiErrorMessage(result.error, INVALID_LINK));
          return;
        }
        setState({
          status: "ready",
          session: {
            accessToken: result.data.access_token,
            email: result.data.user.email ?? "",
          },
        });
        return;
      }

      fail(INVALID_LINK);
    })();
  }, [getUser, verifyOtp]);

  /** Marks the link unusable, e.g. when Supabase asks to re-authenticate. */
  const expire = useCallback(
    (message: string) => setState({ status: "error", message }),
    [],
  );

  return { state, expire };
}
