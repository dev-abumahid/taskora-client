import { useGetPaymentSummaryQuery } from "@/redux/apis/payment.api";
import { CircleDollarSign, Clock, TrendingUp } from "lucide-react";
import { PaymentSummaryCard } from "./payment-summary-card";

/** Total earnings, pending and refunded; "-" if they can't be loaded. */
export function PaymentSummaryCards() {
  const { data, isLoading } = useGetPaymentSummaryQuery();
  const currency = data?.currency;

  return (
    <div className="grid gap-4 md:grid-cols-3">
      <PaymentSummaryCard
        label="Total Earnings"
        amount={data?.totalEarnings}
        currency={currency}
        isLoading={isLoading}
        icon={TrendingUp}
        iconClassName="bg-success/10 text-success"
      />
      <PaymentSummaryCard
        label="Pending"
        amount={data?.totalPending}
        currency={currency}
        isLoading={isLoading}
        icon={Clock}
        iconClassName="bg-accent text-primary"
      />
      <PaymentSummaryCard
        label="Refunded"
        amount={data?.totalRefunded}
        currency={currency}
        isLoading={isLoading}
        icon={CircleDollarSign}
        iconClassName="bg-destructive/10 text-destructive"
      />
    </div>
  );
}
