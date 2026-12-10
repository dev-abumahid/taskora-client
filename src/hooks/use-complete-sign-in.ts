import { resolvePostAuthDestination } from "@/lib/auth-redirect";
import {
  useLazyGetMeQuery,
  useLogoutMutation,
  useRefreshSessionMutation,
  useSyncUserMutation,
  useUpdateProfileMutation,
  useUpdateSupabaseUserMutation,
} from "@/redux/apis/auth.api";
import { setSession } from "@/redux/features/auth.slice";
import { useAppDispatch } from "@/redux/hooks";
import type { T_supabase_session, T_supabase_user } from "@/types/auth";
import { useNavigate } from "react-router";

export const ADMIN_PORTAL_MESSAGE =
  "Access denied. Administrators must use the admin portal to log in.";

const roleLabel = (role: string) =>
  role === "provider"
    ? "Provider"
    : role === "seeker"
      ? "Seeker"
      : role === "admin"
        ? "Admin"
        : "";

type CompleteSignInOptions = {
  redirectTo?: string | null;
  /** Role chosen on the sign-up form (Google sign-up only). */
  selectedRole?: "seeker" | "provider";
  referralCode?: string;
};

/** First and last name from Supabase / Google metadata. */
function nameParts(user: T_supabase_user) {
  const meta = user.user_metadata ?? {};
  if (meta.first_name?.trim()) {
    return [meta.first_name.trim(), meta.last_name?.trim() ?? ""] as const;
  }
  if (meta.given_name?.trim()) {
    return [meta.given_name.trim(), meta.family_name?.trim() ?? ""] as const;
  }
  const [first = "", ...rest] = (meta.full_name ?? meta.name ?? "")
    .trim()
    .split(/\s+/);
  return [first, rest.join(" ")] as const;
}

/**
 * Finishes a sign-in or sign-up (password, Google or email confirmation),
 * following the Flutter app:
 * 1. admins are turned away (they have a separate portal);
 * 2. Google sign-up with the wrong role for an existing account is refused;
 * 3. a new Google account gets its role (and referral) saved on Supabase;
 * 4. the session is stored, so API calls carry the token;
 * 5. a user not yet in the API is created (POST /users/sync) and gets their
 *    name saved (POST /me/profile); failures here never block sign-in;
 * 6. go to `redirectTo` if the role may open it, else the role's home.
 *
 * Resolves to an error message, or `null` on success.
 */
export function useCompleteSignIn() {
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const [getMe] = useLazyGetMeQuery();
  const [syncUser] = useSyncUserMutation();
  const [updateProfile] = useUpdateProfileMutation();
  const [updateSupabaseUser] = useUpdateSupabaseUserMutation();
  const [refreshSession] = useRefreshSessionMutation();
  const [logout] = useLogoutMutation();

  return async (
    initialSession: T_supabase_session,
    { redirectTo, selectedRole, referralCode }: CompleteSignInOptions = {},
  ): Promise<string | null> => {
    let session = initialSession;
    const existingRole = session.user.user_metadata?.role ?? "";

    if (existingRole === "admin") {
      await logout(session.access_token);
      return ADMIN_PORTAL_MESSAGE;
    }
    if (selectedRole && existingRole && existingRole !== selectedRole) {
      await logout(session.access_token);
      return `Login Failed: Wrong role selected. You are registered as a ${roleLabel(existingRole)}.`;
    }

    if (!existingRole) {
      // First Google sign-in: save the role, then refresh so the new
      // token carries it.
      const [first, last] = nameParts(session.user);
      const data: Record<string, string> = { role: selectedRole ?? "seeker" };
      if (first) data.first_name = first;
      if (last) data.last_name = last;
      if (referralCode) {
        data.referral_code = referralCode;
        data.referral_source = "link";
      }
      const updated = await updateSupabaseUser({
        accessToken: session.access_token,
        data,
      });
      if (updated.error) {
        return "We couldn't finish setting up your account. Please try again.";
      }
      const refreshed = await refreshSession(session.refresh_token);
      session = refreshed.data ?? { ...session, user: updated.data };
    }

    dispatch(setSession(session));

    const meta = session.user.user_metadata ?? {};
    const me = await getMe(undefined, false);
    if (me.error && "status" in me.error && me.error.status === 404) {
      await syncUser(
        meta.referral_code
          ? {
              referralCode: meta.referral_code,
              referralSource: meta.referral_source ?? "link",
            }
          : {},
      );
      const [first, last] = nameParts(session.user);
      const avatarUrl = meta.avatar_url ?? meta.picture;
      if (first) {
        await updateProfile({
          firstName: first,
          lastName: last,
          ...(avatarUrl ? { avatarUrl } : {}),
        });
      }
    }

    navigate(
      resolvePostAuthDestination(
        redirectTo ?? meta.pending_redirect_to,
        meta.role || "seeker",
      ),
      { replace: true },
    );
    return null;
  };
}
