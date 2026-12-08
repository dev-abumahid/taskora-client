import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { SquarePen } from "lucide-react";
import { Link } from "react-router";
import { PATHS } from "@/routes/paths";

const solidButtonClass =
  "h-9 px-4 font-semibold transition-shadow hover:bg-primary/90 hover:shadow-md hover:shadow-primary/20";

// Extra props (e.g. onClick from <SheetClose asChild>) are forwarded to the link.
type NavBarActionProps = Omit<React.ComponentProps<typeof Link>, "to">;

export function RequestServiceButton({
  className,
  ...props
}: NavBarActionProps) {
  return (
    <Button asChild className={cn(solidButtonClass, className)}>
      <Link to={PATHS.postTask} {...props}>
        <SquarePen data-icon="inline-start" />
        Request a Service
      </Link>
    </Button>
  );
}

export function BecomeProviderButton({
  className,
  ...props
}: NavBarActionProps) {
  return (
    <Button asChild className={cn(solidButtonClass, className)}>
      <Link to={PATHS.becomeProvider} {...props}>
        Become Provider
      </Link>
    </Button>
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
    </div>
  );
}
