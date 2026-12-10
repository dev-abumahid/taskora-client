import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { formatCurrency, formatTimeAgo } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { T_requested_service } from "@/types/seeker";
import { ArrowRight, Gavel, MapPin, PlusCircle } from "lucide-react";
import { Link } from "react-router";

/** Latest posted tasks currently open for provider bids. */
export function ActiveBiddingsCard({
  requests,
  isLoading,
}: {
  requests: T_requested_service[];
  isLoading: boolean;
}) {
  const recent = requests.slice(0, 5);

  return (
    <Card className="h-full">
      <CardHeader className="flex flex-row items-center justify-between gap-2 border-b pb-4">
        <CardTitle className="text-base font-semibold">
          Active Biddings
        </CardTitle>
        <Button asChild variant="ghost" size="sm" className="text-primary">
          <Link to={PATHS.seekerActiveBidding}>
            View all
            <ArrowRight className="size-4" aria-hidden />
          </Link>
        </Button>
      </CardHeader>
      <CardContent className="pt-4">
        {isLoading ? (
          <div className="space-y-3" aria-busy="true">
            {Array.from({ length: 4 }, (_, idx) => (
              <Skeleton key={idx} className="h-14 rounded-lg" />
            ))}
          </div>
        ) : recent.length === 0 ? (
          <div className="flex min-h-44 flex-col items-center justify-center gap-3 text-center text-sm text-muted-foreground">
            <Gavel className="size-8 text-muted-foreground/60" aria-hidden />
            <p>No tasks currently open for bidding.</p>
            <Button asChild size="sm" variant="outline">
              <Link to={PATHS.postTask}>
                <PlusCircle className="size-4" aria-hidden />
                Post a Task
              </Link>
            </Button>
          </div>
        ) : (
          <ul className="divide-y">
            {recent.map((task) => {
              const bidCount = task.bidCount ?? 0;
              const displayBudget = task.totalBudget ?? task.budgetPrice;
              return (
                <li key={task.id} className="py-3 first:pt-0 last:pb-0">
                  <Link
                    to={PATHS.seekerTaskBids(task.id)}
                    className="group flex items-center justify-between gap-3"
                  >
                    <div className="min-w-0">
                      <p className="truncate text-sm font-semibold text-foreground group-hover:text-primary">
                        {task.title}
                      </p>
                      <p className="mt-0.5 flex items-center gap-1.5 truncate text-xs text-muted-foreground">
                        <MapPin className="size-3 shrink-0" aria-hidden />
                        <span className="truncate">
                          {task.locationText || "Australia"}
                        </span>
                        <span>•</span>
                        <span>{formatTimeAgo(task.createdAt)}</span>
                      </p>
                    </div>
                    <div className="flex shrink-0 flex-col items-end gap-0.5">
                      <span className="text-xs font-semibold text-primary">
                        {bidCount} {bidCount === 1 ? "bid" : "bids"}
                      </span>
                      {displayBudget != null && (
                        <span className="text-xs text-muted-foreground">
                          {formatCurrency(
                            displayBudget,
                            task.currency || "AUD",
                          )}
                        </span>
                      )}
                    </div>
                  </Link>
                </li>
              );
            })}
          </ul>
        )}
      </CardContent>
    </Card>
  );
}
