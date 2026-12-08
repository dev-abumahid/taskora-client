import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { MailCheck } from "lucide-react";
import { Link } from "react-router";

type CheckEmailNoticeProps = {
  email: string;
};

/** Shown after sign-up when the account must be confirmed by email. */
export function CheckEmailNotice({ email }: CheckEmailNoticeProps) {
  return (
    <div className="flex flex-col items-center gap-4 text-center" role="status">
      <span className="flex size-16 items-center justify-center rounded-full bg-accent text-primary">
        <MailCheck className="size-8" aria-hidden />
      </span>
      <h1 className="text-2xl font-bold text-foreground">Check your email</h1>
      <p className="text-sm text-muted-foreground">
        We sent a confirmation link to{" "}
        <span className="font-semibold text-foreground">{email}</span>. Open it
        to activate your account and sign in.
      </p>
      <Button asChild className="mt-2 h-12 w-full rounded-full font-semibold">
        <Link to={`${PATHS.login}?${new URLSearchParams({ email })}`}>
          Back to Sign in
        </Link>
      </Button>
    </div>
  );
}
