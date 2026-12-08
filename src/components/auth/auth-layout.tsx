import { PATHS } from "@/routes/paths";
import type { ReactNode } from "react";
import { Link } from "react-router";

type AuthLayoutProps = {
  children: ReactNode;
};

/** Full-screen photo background with the logo; shared by the auth screens. */
export function AuthLayout({ children }: AuthLayoutProps) {
  return (
    <div className="relative min-h-svh bg-brand-deep">
      <img
        src="/images/auth/background.webp"
        alt=""
        aria-hidden
        className="absolute inset-0 size-full object-cover"
      />

      <div className="relative flex min-h-svh flex-col items-center px-4 py-6 lg:py-10">
        <Link
          to={PATHS.home}
          aria-label="Taskora home"
          className="mb-6 self-center rounded-full bg-background/90 px-4 py-2 shadow-sm lg:absolute lg:top-6 lg:left-10 lg:mb-0 xl:left-24"
        >
          <img src="/logo.svg" alt="Taskora" className="h-7 w-auto lg:h-8" />
        </Link>

        <div className="flex w-full flex-1 items-center justify-center">
          {children}
        </div>
      </div>
    </div>
  );
}
