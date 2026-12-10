import { Button } from "@/components/ui/button";
import { ArrowRight, CircleAlert } from "lucide-react";
import { Link } from "react-router";

/** Actionable banner alerting the seeker when they have unpaid service payments. */
export function PaymentsDueBanner({ dueCount }: { dueCount: number }) {
  if (dueCount <= 0) return null;

  return (
    <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-primary/30 bg-accent/40 p-5">
      <div className="flex items-center gap-3">
        <CircleAlert className="size-5 shrink-0 text-primary" aria-hidden />
        <div>
          <h2 className="text-sm font-semibold text-foreground">
            You have {dueCount} {dueCount === 1 ? "payment" : "payments"} due
          </h2>
          <p className="text-xs text-muted-foreground">
            Complete your pending checkout so your hired provider can get
            started.
          </p>
        </div>
      </div>

      <Button asChild size="sm">
        <Link to="/dashboard/seeker/payment?tab=due">
          Review &amp; Pay
          <ArrowRight className="size-4" aria-hidden />
        </Link>
      </Button>
    </div>
  );
}
