import { CountTabs } from "@/components/provider-jobs/count-tabs";
import { PaymentList } from "@/components/seeker-payments/payment-list";
import { PAYMENT_TABS } from "@/components/seeker-payments/payment-tabs";
import { useTabParam } from "@/hooks/use-tab-param";
import { useGetMyPaymentCountsQuery } from "@/redux/apis/seeker.api";

const PAYMENT_STATUSES = PAYMENT_TABS.map((tab) => tab.value);

/** The seeker's services by payment: All / Due / Paid / Refunded. */
export default function SeekerPaymentPage() {
  const [status, setStatus] = useTabParam(PAYMENT_STATUSES, "all");
  const { data: counts } = useGetMyPaymentCountsQuery();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Payments</h1>
      <CountTabs
        tabs={PAYMENT_TABS}
        value={status}
        onValueChange={setStatus}
        counts={counts?.data}
        listClassName="grid grid-cols-2 sm:flex"
        renderTab={(tab) => <PaymentList status={tab} />}
      />
    </div>
  );
}
