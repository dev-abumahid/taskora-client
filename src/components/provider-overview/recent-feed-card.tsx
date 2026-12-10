import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { formatCurrency, formatTimeAgo } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { Job } from "@/types/service";
import { ArrowRight, MapPin, Newspaper } from "lucide-react";
import { Link } from "react-router";

/** Latest open jobs in the provider feed with quick links to bid. */
export function RecentFeedCard({
  jobs,
  isLoading,
}: {
  jobs: Job[];
  isLoading: boolean;
}) {
  const recent = jobs.slice(0, 5);

  return (
    <Card className="h-full">
      <CardHeader className="flex flex-row items-center justify-between gap-2 border-b pb-4">
        <CardTitle className="text-base font-semibold">
          Latest Open Jobs
        </CardTitle>
        <Button asChild variant="ghost" size="sm" className="text-primary">
          <Link to={PATHS.providerFeed}>
            Browse feed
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
          <div className="flex min-h-44 flex-col items-center justify-center gap-2 text-center text-sm text-muted-foreground">
            <Newspaper className="size-8 text-muted-foreground/60" aria-hidden />
            <p>No open jobs available right now.</p>
          </div>
        ) : (
          <ul className="divide-y">
            {recent.map((job) => (
              <li key={job.id} className="py-3 first:pt-0 last:pb-0">
                <Link
                  to={PATHS.providerFeedDetails(job.id)}
                  className="group flex items-center justify-between gap-3"
                >
                  <div className="min-w-0">
                    <p className="truncate text-sm font-semibold text-foreground group-hover:text-primary">
                      {job.title}
                    </p>
                    <p className="mt-0.5 flex items-center gap-1.5 truncate text-xs text-muted-foreground">
                      <MapPin className="size-3 shrink-0" aria-hidden />
                      <span className="truncate">
                        {job.locationText || "Australia"}
                      </span>
                      <span>•</span>
                      <span>{formatTimeAgo(job.createdAt)}</span>
                    </p>
                  </div>
                  <span className="shrink-0 text-sm font-bold text-primary">
                    {job.budgetPrice != null
                      ? formatCurrency(job.budgetPrice)
                      : "Open"}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </CardContent>
    </Card>
  );
}
