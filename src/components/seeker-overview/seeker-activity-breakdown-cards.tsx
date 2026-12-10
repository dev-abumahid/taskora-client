import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { PATHS } from "@/routes/paths";
import type { T_payment_counts, T_request_counts } from "@/types/seeker";
import {
  ArrowRight,
  CreditCard,
  Heart,
  MessageSquare,
  UsersRound,
} from "lucide-react";
import { Link } from "react-router";

/** Two-column breakdown of request/payment statuses and quick seeker shortcuts. */
export function SeekerActivityBreakdownCards({
  requestCounts,
  paymentCounts,
  favouritesCount,
}: {
  requestCounts?: T_request_counts;
  paymentCounts?: T_payment_counts;
  favouritesCount?: number;
}) {
  const requestRows = [
    { label: "Requested", count: requestCounts?.requested ?? 0 },
    { label: "In Progress", count: requestCounts?.in_progress ?? 0 },
    { label: "Completed", count: requestCounts?.completed ?? 0 },
    { label: "Cancelled", count: requestCounts?.cancelled ?? 0 },
  ];

  const paymentRows = [
    { label: "All", count: paymentCounts?.all ?? 0 },
    { label: "Due", count: paymentCounts?.due ?? 0 },
    { label: "Paid", count: paymentCounts?.paid ?? 0 },
    { label: "Refunded", count: paymentCounts?.refunded ?? 0 },
  ];

  const quickLinks = [
    {
      label:
        favouritesCount && favouritesCount > 0
          ? `Favourite Providers (${favouritesCount})`
          : "Favourite Providers",
      to: PATHS.seekerFavorites,
      icon: Heart,
    },
    {
      label: "Payments & Invoices",
      to: "/dashboard/seeker/payment",
      icon: CreditCard,
    },
    {
      label: "Rewards & Referrals",
      to: PATHS.seekerWallet,
      icon: UsersRound,
    },
    {
      label: "Messages",
      to: PATHS.roleMessages("seeker"),
      icon: MessageSquare,
    },
  ];

  return (
    <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
      <Card>
        <CardHeader className="border-b pb-4">
          <CardTitle className="text-base font-semibold">
            Requests &amp; Payments Breakdown
          </CardTitle>
        </CardHeader>
        <CardContent className="grid grid-cols-1 gap-6 pt-4 sm:grid-cols-2">
          <div className="space-y-2">
            <h3 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
              My Requests
            </h3>
            <ul className="space-y-2">
              {requestRows.map((row) => (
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
              Payments
            </h3>
            <ul className="space-y-2">
              {paymentRows.map((row) => (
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
