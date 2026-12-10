import type { T_feed_query } from "./provider";

export type T_request_status =
  | "requested"
  | "in_progress"
  | "completed"
  | "cancelled";

export type T_requested_services_status = T_request_status | "bidding";

/** The provider hired for a requested service. */
export type T_selected_provider = {
  businessName?: string | null;
  avatarUrl?: string | null;
  avgRating?: number | null;
  categoryNames?: string[];
};

/** A service the seeker posted (GET /jobs/my-requests). */
export type T_requested_service = {
  id: string;
  jobRef?: string;
  title: string;
  description?: string;
  locationText?: string;
  budgetPrice?: number;
  totalBudget?: number;
  currency?: string | null;
  /** posted, bidding, in_progress, completed, cancelled, … */
  status: string;
  category?: { id: string; name: string } | null;
  selectedProviderInfo?: T_selected_provider | null;
  createdAt?: string;
  bidCount?: number;
  topBidPrice?: number | null;
  duration?: string;
  isLongTerm?: boolean;
  hasReviewed?: boolean;
};

/** GET /jobs/my-requests response data. */
export type T_requested_services_page = {
  items: T_requested_service[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /jobs/my-requests query (GetRequestedServicesRequest in Flutter). */
export type T_requested_services_query = Pick<
  T_feed_query,
  "search" | "categoryId" | "locationText"
> & {
  status: T_requested_services_status;
};

/** GET /jobs/my-requests/counts response data. */
export type T_request_counts = Record<T_request_status, number>;

/** POST /reviews body. */
export type T_job_review = {
  jobId: string;
  rating: number;
  deliveredOnBudget: boolean;
  deliveredOnTime: boolean;
  comment: string;
};

/** Provider info on a job bid (GET /jobs/{id}/bids). */
export type T_bid_provider = {
  id: string;
  name: string | { firstName?: string; lastName?: string };
  email?: string | null;
  phone?: string | null;
  avatarUrl?: string | null;
  avgRating?: number | null;
};

/** Job info on a job bid (GET /jobs/{id}/bids). */
export type T_bid_job = {
  id: string;
  title: string;
  description?: string;
  location?: string;
  serviceDuration?: string;
  isLongTerm?: boolean;
  category?: string;
};

/** One bid item on a seeker's posted job. */
export type T_job_bid = {
  id: string;
  createdAt: string;
  offerPrice: number;
  currency?: string;
  status: string;
  provider: T_bid_provider;
  job: T_bid_job;
  conversationId?: string | null;
  unreadMessageCount?: number;
};

/** GET /jobs/{id}/bids response data. */
export type T_job_bids_page = {
  items: T_job_bid[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** POST /jobs/{jobId}/select body. */
export type T_select_bid_body = {
  jobId: string;
  bidId: string;
};

/** GET /wallet/cashback/quote response data. */
export type T_cashback_quote = {
  eligible: boolean;
  jobId: string;
  jobPrice: number;
  cashbackUsagePercent: number;
  maxCashbackAllowed: number;
  availableBalance: number;
  effectiveMaxCashback: number;
  currency: string;
  reason?: string | null;
};

export type T_payment_frequency = "weekly" | "fortnightly" | "monthly";

/** POST /jobs/{id}/contract body. */
export type T_accept_job_contract_body = {
  jobId: string;
  depositAmount: number;
  paymentFrequency: T_payment_frequency;
  earlyTermination: boolean;
  confidentialityClause: boolean;
  additionalClause: string;
};

/** POST /payments/{jobId}/checkout body. */
export type T_payment_checkout_body = {
  jobId: string;
  applyCashback?: number;
  useMaxCashback?: boolean;
};

/** POST /payments/{jobId}/checkout response data. */
export type T_payment_checkout_data = {
  url: string;
  sessionId: string;
};

/** POST /conversations body. */
export type T_create_conversation_body = {
  recipientId: string;
  body: string;
  jobId?: string;
};

/** POST /conversations response data. */
export type T_create_conversation_data = {
  id: string;
};

/** One step of the status rail shown above a service's details. */
export type T_status_rail_step = {
  step: string;
  /** completed, active or pending. */
  state: string;
};

export type T_job_photo = {
  fileUrl: string;
  sortOrder: number;
};

export type T_service_duration =
  | "single_task"
  | "1_month"
  | "3_months"
  | "6_months";

export type T_frequency = "daily" | "custom";

export type T_hours_period = "weekly" | "fortnightly" | "monthly";

/** GET /jobs/{id} response data, as the seeker sees it. */
export type T_service_detail = {
  id: string;
  jobRef?: string;
  title: string;
  description: string;
  locationText: string;
  budgetPrice: number;
  totalBudget?: number;
  topBidPrice?: number | null;
  acceptedOfferPrice?: number | null;
  budgetPeriod?: string | null;
  /** posted, bidding, selected, in_progress, completed, cancelled, … */
  status: string;
  category?: { id: string; name: string } | null;
  serviceDuration?: string | null;
  startDate?: string | null;
  endDate?: string | null;
  isFlexibleTime?: boolean | null;
  startTime?: string | null;
  endTime?: string | null;
  frequency?: string | null;
  scheduledDays?: string[] | null;
  totalHours?: number | string | null;
  totalHoursPeriod?: string | null;
  photos: T_job_photo[];
  postedBy?: string;
  createdAt?: string;
  shortTerm: boolean;
  hasReviewed: boolean;
  subscriptionActive: boolean;
  statusRail: T_status_rail_step[];
  selectedProviderInfo?: T_selected_provider | null;
  paymentStatus?: string | null;
  refundReason?: string | null;
  /** Set once a refund has been issued for the service. */
  refund?: T_job_refund | null;
  currency: string;
};

/** PUT /jobs/{id} body (PutUpdateServiceDetailRequest in Flutter). */
export type T_update_job = {
  title: string;
  description: string;
  categoryId: string;
  locationText: string;
  serviceDuration: T_service_duration;
  startDate: string;
  endDate?: string;
  isFlexibleTime: boolean;
  budgetPrice?: number;
  startTime?: string;
  endTime?: string;
  frequency?: T_frequency;
  scheduledDays?: string[];
  totalHours?: number;
  totalHoursPeriod?: T_hours_period;
  photos: T_job_photo[];
};

/** GET /jobs/{id}/cancel-preview response data. */
export type T_cancel_preview = {
  paidAmount: number;
  cancellationFee: number;
  refundedAmount: number;
  currency: string;
};

/** POST /subscriptions/{id}/cancel body. */
export type T_cancel_subscription = {
  reason: string;
  customReason?: string;
};

/** POST /jobs/refund-request body. */
export type T_refund_request = {
  jobId: string;
  reason: string;
  comments: string;
  evidenceUrls: string[];
};

/** GET /jobs/{id}/contract/pdf response data. */
export type T_contract_pdf = {
  filename: string;
  mimeType: string;
  pdfBase64: string;
};

/** A refund issued for a service (part of GET /jobs/{id}). */
export type T_job_refund = {
  status: string;
  amount: number;
  reason: string;
  comment?: string | null;
  /** Blob URLs; read them through /storage/read-url. */
  attachments?: string[] | null;
};

/** Payment tabs, as sent in the paymentStatus query param. */
export type T_payment_tab = "all" | "due" | "paid" | "refunded";

/** GET /jobs/my-request-payments/counts response data. */
export type T_payment_counts = Record<T_payment_tab, number>;

/** One of the seeker's services with its payment (GET /jobs/my-request-payments). */
export type T_payment_service = {
  id: string;
  jobRef?: string;
  title: string;
  description?: string;
  locationText?: string;
  budgetPrice?: number;
  acceptedOfferPrice?: number | null;
  topBidPrice?: number | null;
  currency?: string | null;
  status: string;
  /** pending, succeeded, refunded, … or null when nothing is due yet. */
  paymentStatus?: string | null;
  invoiceUrl?: string | null;
  category?: { id: string; name: string } | null;
  selectedProviderInfo?: T_selected_provider | null;
  /** e.g. "3 months". */
  duration?: string;
  createdAt?: string;
  isLongTerm?: boolean;
  hasContract?: boolean;
  bidCount?: number;
};

/** GET /jobs/my-request-payments response data. */
export type T_payment_services_page = {
  items: T_payment_service[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /jobs/{id}/contract response data. */
export type T_job_contract = {
  id: string;
  jobId: string;
  depositAmount: number;
  paymentFrequency: string;
  earlyTermination: boolean;
  confidentialityClause: boolean;
  additionalClause?: string | null;
  createdAt?: string;
};

/** A provider the seeker saved (GET /providers/favourites). */
export type T_favourite_provider = {
  id: string;
  name: string;
  avatarUrl: string;
  /** Where the provider is based, e.g. "NSW". */
  state: string;
  ratePerHourWeekday: number | null;
  skills: string[];
  avgRating: number;
  categories: string[];
  jobSuccessRate: number;
  isFavourite: boolean;
};

/** GET /providers/favourites response data. */
export type T_favourite_providers_page = {
  items: T_favourite_provider[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /providers/favourites filters; `state` is the location text. */
export type T_favourite_providers_query = {
  search?: string;
  categoryId?: string;
  state?: string;
};

/** A saved payment card (GET /payments/cards). */
export type T_saved_card = {
  cardId: string;
  brand: string;
  last4: string;
  /** e.g. "08/27". */
  expires: string;
  isDefault: boolean;
};
