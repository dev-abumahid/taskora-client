import { PATHS } from "@/routes/paths";

const PENDING_AUTH_KEY = "taskora.pendingAuth";

/** Each role's own area; a user is never sent into another role's area. */
const ROLE_AREAS: Record<string, string> = {
  provider: PATHS.providerHome,
  seeker: PATHS.seekerHome,
  admin: PATHS.adminHome,
};

/** Accepts only same-site paths ("/x"), never "//host" or full URLs. */
export function safeRedirectPath(value: string | null | undefined) {
  if (!value || !value.startsWith("/") || /^\/[/\\]/.test(value)) return null;
  return value;
}

export function roleHome(role: string) {
  return ROLE_AREAS[role] ?? PATHS.seekerHome;
}

/**
 * Where to go after signing in: the requested page if this role may open it,
 * otherwise the role's home (same rule as the Flutter app).
 */
export function resolvePostAuthDestination(
  redirectTo: string | null | undefined,
  role: string,
) {
  const path = safeRedirectPath(redirectTo);
  if (!path) return roleHome(role);
  const otherRoleArea = Object.entries(ROLE_AREAS).some(
    ([areaRole, area]) => areaRole !== role && path.startsWith(area),
  );
  return otherRoleArea ? roleHome(role) : path;
}

/** Context a sign-in carries across the Google round trip. */
export type PendingAuth = {
  redirectTo: string | null;
  /** Role picked on the sign-up form; absent when coming from login. */
  role?: "seeker" | "provider";
  referralCode?: string;
};

export const pendingAuth = {
  save: ({ redirectTo, ...rest }: PendingAuth) => {
    sessionStorage.setItem(
      PENDING_AUTH_KEY,
      JSON.stringify({ redirectTo: safeRedirectPath(redirectTo), ...rest }),
    );
  },
  take: (): PendingAuth => {
    const raw = sessionStorage.getItem(PENDING_AUTH_KEY);
    sessionStorage.removeItem(PENDING_AUTH_KEY);
    try {
      const value = raw ? (JSON.parse(raw) as PendingAuth) : null;
      return { ...value, redirectTo: safeRedirectPath(value?.redirectTo) };
    } catch {
      return { redirectTo: null };
    }
  },
};
