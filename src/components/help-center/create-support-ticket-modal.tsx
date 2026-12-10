import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { CircleCheck, Headset, LogIn } from "lucide-react";
import { useState, type ReactNode } from "react";
import { Link, useLocation } from "react-router";
import { SupportTicketForm } from "./support-ticket-form";

function SubmittedState() {
  return (
    <div className="flex flex-col items-center gap-3 py-2 text-center">
      <CircleCheck className="size-12 text-success" aria-hidden />
      <DialogTitle className="text-lg">Ticket Submitted!</DialogTitle>
      <DialogDescription>
        Our helpdesk team will get back to you shortly.
      </DialogDescription>
      <DialogClose asChild>
        <Button className="mt-2 w-full">Close</Button>
      </DialogClose>
    </div>
  );
}

function LoginPrompt() {
  const { pathname } = useLocation();
  const loginUrl = `${PATHS.login}?redirectTo=${encodeURIComponent(pathname)}`;

  return (
    <div className="flex flex-col gap-3">
      <p className="text-sm text-muted-foreground">
        Please log in so our team can link your ticket to your account and reply
        to you.
      </p>
      <Button asChild className="h-11 w-full">
        <Link to={loginUrl}>
          <LogIn data-icon="inline-start" />
          Log in to contact support
        </Link>
      </Button>
    </div>
  );
}

type CreateSupportTicketModalProps = {
  trigger?: ReactNode;
  triggerClassName?: string;
};

/** "Contact Support" modal: ticket form for signed-in users, login prompt for guests. */
export function CreateSupportTicketModal({
  trigger,
  triggerClassName,
}: CreateSupportTicketModalProps) {
  const isLoggedIn = useAppSelector((state) => Boolean(state.auth.id));
  const [open, setOpen] = useState(false);
  const [submitted, setSubmitted] = useState(false);

  const onOpenChange = (next: boolean) => {
    setOpen(next);
    // Start with a fresh form next time.
    if (!next) setSubmitted(false);
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        {trigger ?? (
          <button
            type="button"
            aria-label="Support"
            title="Support"
            className={triggerClassName}
          >
            <Headset className="size-5" />
          </button>
        )}
      </DialogTrigger>
      <DialogContent className="sm:max-w-100">
        {submitted ? (
          <SubmittedState />
        ) : (
          <>
            <DialogHeader>
              <DialogTitle>Contact Support</DialogTitle>
              <DialogDescription>
                Reach out to our helpdesk team for assistance with your account,
                services, or payments
              </DialogDescription>
            </DialogHeader>
            {isLoggedIn ? (
              <SupportTicketForm onSubmitted={() => setSubmitted(true)} />
            ) : (
              <LoginPrompt />
            )}
          </>
        )}
      </DialogContent>
    </Dialog>
  );
}

export default CreateSupportTicketModal;
