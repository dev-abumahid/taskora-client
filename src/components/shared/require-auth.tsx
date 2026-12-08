import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import type { ReactNode } from "react";
import { Navigate, useLocation } from "react-router";

type RequireAuthProps = {
  children: ReactNode;
};

/** Sends signed-out visitors to login, then back to this page. */
export function RequireAuth({ children }: RequireAuthProps) {
  const isSignedIn = useAppSelector((state) => Boolean(state.auth.accessToken));
  const location = useLocation();

  if (!isSignedIn) {
    const redirectTo = `${location.pathname}${location.search}`;
    return (
      <Navigate
        to={`${PATHS.login}?${new URLSearchParams({ redirectTo })}`}
        replace
      />
    );
  }
  return <>{children}</>;
}
