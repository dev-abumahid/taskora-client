import { Button } from "@/components/ui/button";
import { Mail } from "lucide-react";

type ResetEmailSentNoticeProps = {
  email: string;
  onTryAnotherEmail: () => void;
};

/** Shown once the password reset link has been sent. */
export function ResetEmailSentNotice({
  email,
  onTryAnotherEmail,
}: ResetEmailSentNoticeProps) {
  return (
    <div className="flex flex-col items-center text-center" role="status">
      <span className="flex size-20 items-center justify-center rounded-full bg-brand-orange/10 text-brand-orange">
        <Mail className="size-12" aria-hidden />
      </span>
      <h2 className="mt-6 text-xl font-bold text-foreground">
        Check your email
      </h2>
      <p className="mt-2 text-sm text-muted-foreground">
        We sent a password reset link to{" "}
        <span className="font-medium break-all text-brand-orange">
          {email || "your inbox"}
        </span>
      </p>
      <Button
        type="button"
        variant="outline"
        onClick={onTryAnotherEmail}
        className="mt-8 h-12 w-full rounded-full text-base font-semibold"
      >
        Try a different mail
      </Button>
    </div>
  );
}
