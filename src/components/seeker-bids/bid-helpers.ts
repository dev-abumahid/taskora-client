import type { T_bid_provider, T_payment_frequency } from "@/types/seeker";

/** Extracts display name from string or `{ firstName, lastName }` provider name. */
export function getProviderName(provider: T_bid_provider): string {
  if (typeof provider.name === "string") {
    return provider.name.trim() || provider.email || "Provider";
  }
  const full = [provider.name?.firstName, provider.name?.lastName]
    .filter(Boolean)
    .join(" ")
    .trim();
  return full || provider.email || "Provider";
}

/** Two-letter initials fallback for provider avatar. */
export function getProviderInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return "P";
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
}

/** Computes deposit/installment amount for long-term contract frequency. */
export function calculateContractInstallment(
  totalAmount: number,
  durationString: string | undefined,
  frequency: T_payment_frequency,
): number {
  const parsedMonths = Number.parseInt(
    (durationString ?? "1").split("_")[0] ?? "1",
    10,
  );
  const months = Number.isFinite(parsedMonths) && parsedMonths > 0 ? parsedMonths : 1;

  const periodsPerMonth: Record<T_payment_frequency, number> = {
    weekly: 4,
    fortnightly: 2,
    monthly: 1,
  };
  const periods = months * periodsPerMonth[frequency];
  return periods > 0 ? Number((totalAmount / periods).toFixed(2)) : totalAmount;
}

/** Saves return context in sessionStorage and navigates to Stripe Checkout. */
export function redirectToStripeCheckout(params: {
  checkoutUrl: string;
  jobId: string;
  jobType: "single_task" | "contract";
}) {
  sessionStorage.setItem(
    "return_to",
    `${window.location.pathname}${window.location.search}`,
  );
  sessionStorage.setItem("post_action", params.jobType);
  sessionStorage.setItem("job_id", params.jobId);
  window.location.href = params.checkoutUrl;
}
