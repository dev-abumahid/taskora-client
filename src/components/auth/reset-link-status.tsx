import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { CircleAlert, CircleCheck, Loader2 } from "lucide-react";
import { Link } from "react-router";

type ResetLinkStatusProps =
  | { status: "verifying" }
  | { status: "error"; message: string }
  | { status: "updated"; email: string };

/** Card body for the reset link while it is checked, invalid, or used. */
export function ResetLinkStatus(props: ResetLinkStatusProps) {
  if (props.status === "verifying") {
    return (
      <div className="flex flex-col items-center gap-4 py-4" role="status">
        <Loader2 className="size-8 animate-spin text-primary" aria-hidden />
        <p className="text-sm text-muted-foreground">Verifying reset link…</p>
      </div>
    );
  }

  if (props.status === "error") {
    return (
      <div
        className="flex flex-col items-center gap-4 text-center"
        role="alert"
      >
        <CircleAlert className="size-12 text-destructive" aria-hidden />
        <p className="text-sm text-destructive">{props.message}</p>
        <Button asChild className="mt-2 h-12 w-full rounded-full font-semibold">
          <Link to={PATHS.forgotPassword}>Request New Link</Link>
        </Button>
      </div>
    );
  }

  const loginLink = props.email
    ? `${PATHS.login}?${new URLSearchParams({ email: props.email })}`
    : PATHS.login;
  return (
    <div className="flex flex-col items-center gap-4 text-center" role="status">
      <CircleCheck className="size-12 text-primary" aria-hidden />
      <p className="text-sm text-muted-foreground">
        Password has been updated successfully.
      </p>
      <Button asChild className="mt-2 h-12 w-full rounded-full font-semibold">
        <Link to={loginLink}>Back to Sign in</Link>
      </Button>
    </div>
  );
}
