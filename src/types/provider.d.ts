import type { Job } from "./service";

/** Filters for GET /jobs/feed (GetFeedRequest in the Flutter app). */
export type T_feed_query = {
  search?: string;
  locationText?: string;
  categoryId?: string;
  minPrice?: number;
  maxPrice?: number;
};

/** One page of the provider feed. */
export type T_feed_page = {
  items: Job[];
};

export type T_bid_status = "bidding" | "accepted" | "declined";

/** The job a bid was placed on (GET /bids/my). */
export type T_bid_job = {
  id: string;
  jobRef?: string;
  title: string;
  description?: string;
  budgetPrice?: number;
  locationText?: string;
  category?: { id: string; name: string } | null;
  createdAt?: string;
};

export type T_my_bid = {
  id: string;
  status: T_bid_status | (string & {});
  price: number;
  currency?: string;
  createdAt?: string;
  updatedAt?: string;
  seekerName?: string;
  job: T_bid_job;
};

/** GET /bids/my response data. */
export type T_my_bids_page = {
  items: T_my_bid[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /bids/my query (GetMyBidsRequest in Flutter). */
export type T_my_bids_query = T_feed_query & {
  bidStatus: T_bid_status;
};

/** GET /bids/my/counts response data. */
export type T_bid_counts = Record<T_bid_status, number>;

export type T_service_status =
  | "to_do"
  | "in_progress"
  | "completed"
  | "cancelled";

/** A job the provider was hired for (GET /jobs/my-services). */
export type T_my_service = {
  id: string;
  title: string;
  description?: string;
  locationText?: string;
  price: number;
  status: T_service_status | (string & {});
  jobRef?: string;
  categoryName?: string;
  selectedProviderInfo?: Record<string, unknown> | null;
  createdAt?: string;
  bidCount?: number;
  assignedAt?: string;
};

/** GET /jobs/my-services response data. */
export type T_my_services_page = {
  items: T_my_service[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
};

/** GET /jobs/my-services query (GetMyServicesRequest in Flutter). */
export type T_my_services_query = T_feed_query & {
  status: T_service_status;
};

/** GET /jobs/my-services/counts response data. */
export type T_service_counts = Record<T_service_status, number>;

/** PATCH /jobs/{id}/status */
export type T_job_status_update = {
  jobId: string;
  status: Extract<T_service_status, "in_progress" | "completed">;
};

/** The provider's own bid on a job, as returned with the job's details. */
export type T_job_my_bid = {
  id: string;
  price: number;
  status: "submitted" | "accepted" | "declined" | (string & {});
};

export type T_job_photo = {
  fileUrl: string;
  sortOrder?: number;
};

/** GET /jobs/{id} response data (FeedDetailData in Flutter). */
export type T_job_detail = {
  id: string;
  jobRef?: string;
  title: string;
  description?: string;
  locationText?: string;
  budgetPrice?: number;
  status: string;
  category?: { id?: string; name?: string } | null;
  photos?: T_job_photo[];
  postedBy?: string;
  createdAt?: string;
  shortTerm?: boolean;
  serviceDuration?: string | null;
  currency?: string;
  myBid?: T_job_my_bid | null;
};

/** Body of POST /jobs/{id}/bids and PATCH /bids/{id}. */
export type T_bid_body = {
  price: number;
  message: string;
};
