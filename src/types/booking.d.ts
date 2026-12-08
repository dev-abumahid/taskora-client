/** Booking as sent by GET /bookings/my; some fields come in more than one shape. */
export type T_booking_raw = {
  id: string | number;
  jobId?: string | number;
  clientName?: string;
  category?: { id?: string; name?: string } | string | null;
  engagement?: "single" | "subscription" | (string & {});
  durationMonths?: number | string | { months?: number } | null;
  status?: string;
  createdAt?: string;
};

/** A booking in the provider's list (BookingListItem in Flutter). */
export type T_booking = {
  id: string;
  jobId?: string;
  clientName?: string;
  categoryName?: string;
  engagement: string;
  durationMonths?: number;
  status: string;
  createdAt?: string;
};

export type T_booking_status = "pending" | "processed" | "rejected";

export type T_bookings_page = {
  items: T_booking[];
};
