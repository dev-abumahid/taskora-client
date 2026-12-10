/** Booking as sent by GET /bookings/my; some fields come in more than one shape. */
export type T_booking_raw = {
  id: string | number;
  jobId?: string | number;
  clientName?: string;
  providerName?: string;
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
  providerName?: string;
  categoryName?: string;
  engagement: string;
  durationMonths?: number;
  status: string;
  createdAt?: string;
};

export type T_booking_status = "pending" | "processed" | "rejected";

export type T_booking_status_action = "selected" | "rejected";

export type T_bookings_page = {
  items: T_booking[];
};

export type T_booking_photo_raw =
  | string
  | {
      url?: string;
      fileUrl?: string;
      blobUrl?: string;
      photoUrl?: string;
      imageUrl?: string;
      path?: string;
      src?: string;
    };

/** Booking detail as sent by GET /bookings/{id}. */
export type T_booking_detail_raw = {
  id: string | number;
  description?: string | null;
  category?: { id?: string; name?: string; title?: string } | string | null;
  engagement?: string;
  durationMonths?:
    | number
    | string
    | { months?: number; from?: string; days?: string }
    | null;
  locationText?: string | { text?: string; display?: string } | null;
  status?: string;
  photos?: T_booking_photo_raw[] | null;
  clientName?: string | null;
  clientAvatarUrl?: string | { url?: string } | null;
  clientId?: string | number | null;
  providerName?: string | null;
  providerAvatarUrl?: string | { url?: string } | null;
  providerId?: string | number | null;
  seekerId?: string | number | null;
  userId?: string | number | null;
  client?: { id?: string | number; _id?: string | number } | null;
  conversationId?: string | number | null;
  createdAt?: string | null;
};

/** Parsed booking detail for the provider modal (BookingDetail in Flutter). */
export type T_booking_detail = {
  id: string;
  description?: string;
  categoryName?: string;
  engagement: string;
  durationMonths?: number;
  durationFrom?: string;
  durationDays?: string;
  locationText?: string;
  status: string;
  photoUrls: string[];
  clientName?: string;
  clientAvatarUrl?: string;
  clientId?: string;
  providerName?: string;
  providerAvatarUrl?: string;
  providerId?: string;
  conversationId?: string;
  createdAt?: string;
};
