import type { CountTab } from "@/components/provider-jobs/count-tabs";
import type { T_payment_tab } from "@/types/seeker";

export const PAYMENT_TABS: CountTab<T_payment_tab>[] = [
  { value: "all", label: "All" },
  { value: "due", label: "Due" },
  { value: "paid", label: "Paid" },
  { value: "refunded", label: "Refunded" },
];

/** Classes shared by the buttons beside the provider on a payment card. */
export const PAYMENT_ACTION_CLASS = "relative z-10 h-11 w-full lg:w-52";
