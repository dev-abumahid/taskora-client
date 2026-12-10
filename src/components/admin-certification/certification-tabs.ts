import type { T_certification_status } from "@/types/admin";

export const CERTIFICATION_TABS: {
  value: T_certification_status;
  label: string;
}[] = [
  { value: "pending", label: "Pending" },
  { value: "accepted", label: "Accepted" },
  { value: "rejected", label: "Rejected" },
];
