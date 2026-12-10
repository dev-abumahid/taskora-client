import type { T_payment_status } from "@/types/payment";

export const PAYMENT_TABS: { value: T_payment_status; label: string }[] = [
  { value: "paid", label: "Paid" },
  { value: "pending", label: "Pending" },
  { value: "refunded", label: "Refunded" },
];

export const PAYMENT_STATUSES = PAYMENT_TABS.map((tab) => tab.value);
