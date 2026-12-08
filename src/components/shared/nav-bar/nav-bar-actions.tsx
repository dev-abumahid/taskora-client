import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { SquarePen } from "lucide-react";
import { Link } from "react-router";
import { PATHS } from "@/routes/paths";

// Extra props (e.g. onClick from <SheetClose asChild>) are forwarded to the link.
type NavBarActionProps = Omit<React.ComponentProps<typeof Link>, "to">;

type AnimatedBorderLinkProps = NavBarActionProps & {
  to: string;
};

/**
 * Outlined link whose primary-coloured border has a highlight that keeps
 * spinning around it. The spinning gradient sits behind a solid inner layer,
 * so only a 2px ring of it shows.
 */
function AnimatedBorderLink({
  to,
  className,
  children,
  ...props
}: AnimatedBorderLinkProps) {
  return (
    <Button
      asChild
      variant="ghost"
      className={cn(
        "group/animated relative isolate h-9 overflow-hidden px-4 font-semibold text-primary hover:bg-transparent hover:text-primary",
        className,
      )}
    >
      <Link to={to} {...props}>
        <span
          aria-hidden
          className="absolute top-1/2 left-1/2 -z-20 aspect-square w-[200%] -translate-1/2 animate-[spin_3s_linear_infinite] bg-primary/20 bg-[conic-gradient(from_0deg,transparent_0%,transparent_55%,var(--color-primary)_85%,transparent_100%)] motion-reduce:animate-none motion-reduce:bg-primary"
        />
        <span
          aria-hidden
          className="absolute inset-0.5 -z-10 rounded-[calc(var(--radius-lg)-2px)] bg-card transition-colors group-hover/animated:bg-accent"
        />
        {children}
      </Link>
    </Button>
  );
}

export function RequestServiceButton(props: NavBarActionProps) {
  return (
    <AnimatedBorderLink to={PATHS.postTask} {...props}>
      <SquarePen data-icon="inline-start" />
      Request a Service
    </AnimatedBorderLink>
  );
}

export function BecomeProviderButton(props: NavBarActionProps) {
  return (
    <AnimatedBorderLink to={PATHS.becomeProvider} {...props}>
      Become Provider
    </AnimatedBorderLink>
  );
}

/** Login text link + outlined Sign Up button; shown on every screen size. */
export function AuthActions() {
  return (
    <div className="flex items-center gap-1 sm:gap-2">
      <Button
        asChild
        variant="outline"
        className="h-9 px-2 font-semibold text-foreground hover:bg-transparent hover:text-primary sm:px-3"
      >
        <Link to={PATHS.login}>Login</Link>
      </Button>
      <Button
        asChild
        className="h-9 px-2 font-semibold text-primary-foreground transition-shadow hover:bg-primary/90 hover:text-primary-foreground hover:shadow-md hover:shadow-primary/20 sm:px-3"
      >
        <Link to={PATHS.signup}>Register Now</Link>
      </Button>
    </div>
  );
}
