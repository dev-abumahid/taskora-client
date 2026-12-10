import { roleHome } from "@/lib/auth-redirect";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import type { ReactNode } from "react";
import { Navigate, Outlet, useLocation } from "react-router";

export type UserRole = "provider" | "seeker" | "admin";

type RouteGuardProps = {
  /** Roles allowed to access the wrapped route(s). Omit to allow any signed-in user. */
  allowedRoles?: UserRole[];
  /** Fallback path when the signed-in user's role is not allowed. Defaults to the user's role home. */
  redirectTo?: string;
  /** Optional layout or element to render; defaults to `<Outlet />` when used as a route wrapper. */
  children?: ReactNode;
};

/** Protects routes by requiring authentication and optionally restricting access by user role. */
export function RouteGuard({
  allowedRoles,
  redirectTo,
  children,
}: RouteGuardProps) {
  const { accessToken, role } = useAppSelector((state) => state.auth);

  const location = useLocation();

  if (!accessToken) {
    const next = `${location.pathname}${location.search}`;
    return (
      <Navigate
        to={`${PATHS.login}?${new URLSearchParams({ redirectTo: next })}`}
        replace
      />
    );
  }

  if (allowedRoles && !allowedRoles.includes(role as UserRole)) {
    return <Navigate to={redirectTo ?? roleHome(role)} replace />;
  }

  return <>{children ?? <Outlet />}</>;
}

export default RouteGuard;
