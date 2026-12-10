import { Button } from "@/components/ui/button";
import { formatCurrency } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { T_requested_service } from "@/types/seeker";
import { Link } from "react-router";

type RequestBiddingSectionProps = {
  service: T_requested_service;
};

/** Bid count, top bid and "View Bids" for a service that is open for bids. */
export function RequestBiddingSection({ service }: RequestBiddingSectionProps) {
  const bidCount = service.bidCount ?? 0;

  return (
    <div className="flex flex-col gap-3 border-t pt-4 lg:flex-row lg:items-center lg:justify-between">
      <div className="flex flex-wrap items-center gap-x-4 gap-y-1">
        <span className="text-xl font-semibold text-primary">
          {bidCount} {bidCount === 1 ? "Bid" : "Bids"}
        </span>
        <span className="text-base text-muted-foreground">
          Top Bid:{" "}
          <span className="font-semibold text-foreground">
            {formatCurrency(
              service.topBidPrice ?? 0,
              service.currency ?? "AUD",
            )}
          </span>
        </span>
      </div>
      <Button
        asChild
        variant="outline"
        className="relative z-10 h-11 w-full font-semibold lg:w-45"
      >
        <Link
          to={PATHS.seekerTaskBids(service.id)}
          aria-label={`View bids: ${service.title}`}
        >
          View Bids
        </Link>
      </Button>
    </div>
  );
}
