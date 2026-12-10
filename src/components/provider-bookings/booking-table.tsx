import { Button } from "@/components/ui/button";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { T_booking } from "@/types/booking";
import { useState } from "react";
import { BookingDetailsModal } from "./booking-details-modal";
import { BookingStatusBadge } from "./booking-status-badge";
import { durationLabel } from "./booking-tabs-config";

const COLUMNS = ["Client", "Category", "Duration", "Status", "Details"];

type BookingTableProps = {
  bookings: T_booking[];
  role?: "provider" | "seeker";
};

/**
 * Five equal columns, as in the Flutter web table. Below 720px wide the
 * table scrolls sideways inside its card instead of squashing the columns.
 */
export function BookingTable({
  bookings,
  role = "provider",
}: BookingTableProps) {
  const [selectedBookingId, setSelectedBookingId] = useState<string | null>(
    null,
  );
  const columns = [
    role === "seeker" ? "Provider" : "Client",
    ...COLUMNS.slice(1),
  ];

  return (
    <>
      <Table className="min-w-180 table-fixed">
      <TableHeader>
        <TableRow className="bg-muted/50 hover:bg-muted/50">
          {columns.map((column) => (
            <TableHead
              key={column}
              className="w-1/5 px-6 py-4 text-xs font-semibold text-muted-foreground sm:text-sm"
            >
              {column}
            </TableHead>
          ))}
        </TableRow>
      </TableHeader>
      <TableBody>
        {bookings.map((booking) => {
          const counterpartyName =
            role === "seeker"
              ? booking.providerName || "N/A"
              : booking.clientName || "N/A";
          return (
          <TableRow key={booking.id}>
            <TableCell className="truncate px-6 py-4">
              {counterpartyName}
            </TableCell>
            <TableCell className="truncate px-6 py-4">
              {booking.categoryName || "N/A"}
            </TableCell>
            <TableCell className="truncate px-6 py-4">
              {durationLabel(booking.durationMonths)}
            </TableCell>
            <TableCell className="px-6 py-4">
              <BookingStatusBadge status={booking.status} />
            </TableCell>
            <TableCell className="px-6 py-3">
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={() => setSelectedBookingId(booking.id)}
                aria-label={`View booking from ${counterpartyName}`}
                className="border-primary px-3 text-primary hover:bg-accent hover:text-primary dark:border-primary dark:bg-transparent dark:hover:bg-accent"
              >
                View ›
              </Button>
            </TableCell>
          </TableRow>
          );
        })}
      </TableBody>
    </Table>

      <BookingDetailsModal
        bookingId={selectedBookingId}
        open={selectedBookingId !== null}
        role={role}
        onOpenChange={(open) => {
          if (!open) setSelectedBookingId(null);
        }}
      />
    </>
  );
}
