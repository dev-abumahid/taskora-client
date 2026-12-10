import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import type { T_bid_counts, T_service_counts } from "@/types/provider";
import { ArrowRight, CreditCard, Flag, UsersRound } from "lucide-react";
import { Link } from "react-router";

/** Two-column breakdown of service/bid statuses and quick dashboard shortcuts. */
export function ActivityBreakdownCards({
  serviceCounts,
  bidCounts,
}: {
  serviceCounts?: T_service_counts;
  bidCounts?: T_bid_counts;
}) {
  const serviceRows = [
    { label: "To Do", count: serviceCounts?.to_do ?? 0 },
    { label: "In Progress", count: serviceCounts?.in_progress ?? 0 },
    { label: "Completed", count: serviceCounts?.completed ?? 0 },
    { label: "Cancelled", count: serviceCounts?.cancelled ?? 0 },
  ];

  const bidRows = [
    { label: "Pending Bids", count: bidCounts?.bidding ?? 0 },
    { label: "Accepted", count: bidCounts?.accepted ?? 0 },
    { label: "Declined", count: bidCounts?.declined ?? 0 },
  ];

  const quickLinks = [
    {
      label: "Payments & Invoices",
      to: "/dashboard/provider/payment",
      icon: CreditCard,
    },
    {
      label: "Rewards & Referrals",
      to: "/dashboard/provider/referral",
      icon: UsersRound,
    },
    {
      label: "Submit a Report",
      to: "/dashboard/provider/report",
      icon: Flag,
    },
  ];

  return (
    <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
      <Card>
        <CardHeader className="border-b pb-4">
          <CardTitle className="text-base font-semibold">
            Services &amp; Bids Breakdown
          </CardTitle>
        </CardHeader>
        <CardContent className="grid grid-cols-1 gap-6 pt-4 sm:grid-cols-2">
          <div className="space-y-2">
            <h3 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
              My Services
            </h3>
            <ul className="space-y-2">
              {serviceRows.map((row) => (
                <li
                  key={row.label}
                  className="flex items-center justify-between text-sm"
                >
                  <span className="text-muted-foreground">{row.label}</span>
                  <span className="font-semibold text-foreground">
                    {row.count}
                  </span>
                </li>
              ))}
            </ul>
          </div>

          <div className="space-y-2">
            <h3 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
              My Bids
            </h3>
            <ul className="space-y-2">
              {bidRows.map((row) => (
                <li
                  key={row.label}
                  className="flex items-center justify-between text-sm"
                >
                  <span className="text-muted-foreground">{row.label}</span>
                  <span className="font-semibold text-foreground">
                    {row.count}
                  </span>
                </li>
              ))}
            </ul>
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader className="border-b pb-4">
          <CardTitle className="text-base font-semibold">
            Quick Shortcuts
          </CardTitle>
        </CardHeader>
        <CardContent className="flex flex-col gap-2 pt-4">
          {quickLinks.map((item) => {
            const Icon = item.icon;
            return (
              <Link
                key={item.to}
                to={item.to}
                className="flex items-center justify-between rounded-lg border p-3 text-sm font-medium text-foreground transition-colors hover:border-primary/40 hover:bg-accent/30"
              >
                <span className="flex items-center gap-2.5">
                  <Icon className="size-4 text-primary" aria-hidden />
                  {item.label}
                </span>
                <ArrowRight
                  className="size-4 text-muted-foreground"
                  aria-hidden
                />
              </Link>
            );
          })}
        </CardContent>
      </Card>
    </div>
  );
}
