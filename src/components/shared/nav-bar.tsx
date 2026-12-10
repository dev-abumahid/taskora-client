import { cn } from "@/lib/utils";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { Link } from "react-router";
import {
  AuthActions,
  BecomeProviderButton,
  RequestServiceButton,
} from "./nav-bar/nav-bar-actions";
import { NavBarLink } from "./nav-bar/nav-bar-link";
import { NavBarMobileMenu } from "./nav-bar/nav-bar-mobile-menu";
import { NavBarUserMenu } from "./nav-bar/nav-bar-user-menu";
import { NAV_LINKS } from "./nav-bar/nav-links";

type NavBarProps = {
  /** No background or bottom border, e.g. over a hero image. */
  transparent?: boolean;
  hideRequestService?: boolean;
};

/** Public site header, ported from old_flutter/lib/shared/widgets/web_nav_bar.dart. */
export function NavBar({
  transparent = false,
  hideRequestService = false,
}: NavBarProps) {
  const isSignedIn = useAppSelector((state) => Boolean(state.auth.id));

  return (
    <header
      className={cn(
        "sticky top-0 z-40 flex h-18 items-center gap-2 px-4 sm:px-5 xl:gap-0 xl:px-6 2xl:px-12",
        transparent ? "bg-transparent" : "border-b bg-card",
      )}
    >
      <NavBarMobileMenu
        hideRequestService={hideRequestService}
        isSignedIn={isSignedIn}
      />

      <Link to={PATHS.home} aria-label="Taskora home" className="shrink-0">
        <img src="/logo.svg" alt="Taskora" className="h-8 w-auto xl:h-10" />
      </Link>

      {/* Desktop navigation */}
      <nav className="ml-5 hidden items-center gap-1 xl:flex 2xl:ml-7 2xl:gap-3">
        {NAV_LINKS.map((link) => (
          <NavBarLink key={link.to} {...link} />
        ))}

        <BecomeProviderButton className="hidden xl:inline-flex" />
        <RequestServiceButton className="hidden xl:inline-flex" />
      </nav>

      <div className="ml-auto flex items-center gap-2 2xl:gap-4">
        {isSignedIn ? (
          <NavBarUserMenu />
        ) : (
          <>
            <AuthActions />
          </>
        )}
      </div>
    </header>
  );
}
