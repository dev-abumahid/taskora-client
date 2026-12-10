import { BookingStatusBadge } from "@/components/provider-bookings/booking-status-badge";
import { durationLabel } from "@/components/provider-bookings/booking-tabs-config";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import type { T_booking } from "@/types/booking";
import { ArrowRight, CalendarCheck } from "lucide-react";
import { Link } from "react-router";

/** Compact list of the seeker's latest bookings with a link to the full bookings page. */
export function SeekerRecentBookingsCard({
  bookings,
  isLoading,
}: {
  bookings: T_booking[];
  isLoading: boolean;
}) {
  const recent = bookings.slice(0, 5);

  return (
    <Card className="h-full">
      <CardHeader className="flex flex-row items-center justify-between gap-2 border-b pb-4">
        <CardTitle className="text-base font-semibold">
          Recent Bookings
        </CardTitle>
        <Button asChild variant="ghost" size="sm" className="text-primary">
          <Link to="/dashboard/seeker/my-booking">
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
          <div className="flex min-h-44 flex-col items-center justify-center gap-2 text-center text-sm text-muted-foreground">
            <CalendarCheck
              className="size-8 text-muted-foreground/60"
              aria-hidden
            />
            <p>No bookings yet.</p>
          </div>
        ) : (
          <ul className="divide-y">
            {recent.map((booking) => (
              <li
                key={booking.id}
                className="flex items-center justify-between gap-3 py-3 first:pt-0 last:pb-0"
              >
                <div className="min-w-0">
                  <p className="truncate text-sm font-semibold text-foreground">
                    {booking.providerName || "Provider"}
                  </p>
                  <p className="truncate text-xs text-muted-foreground">
                    {booking.categoryName || "General"} •{" "}
                    {durationLabel(booking.durationMonths)}
                  </p>
                </div>
                <BookingStatusBadge status={booking.status} />
              </li>
            ))}
          </ul>
        )}
      </CardContent>
    </Card>
  );
}
