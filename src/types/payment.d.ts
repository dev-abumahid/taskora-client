export type T_payment_status = "paid" | "pending" | "refunded";

/** GET /payments/provider/summary response data. */
export type T_payment_summary = {
  totalEarnings: number;
  totalPending: number;
  totalRefunded: number;
  currency: string;
};

/** One row of GET /payments/provider/list. */
export type T_payment = {
  id: string;
  jobId: string;
  jobTitle: string;
  clientName: string;
  amount: number;
  currency: string;
  status: string;
  invoiceUrl?: string | null;
  createdAt: string;
};

export type T_payments_page = {
  items: T_payment[];
  page: number;
  totalPages: number;
};
