import { PaymentList } from "@/components/provider-payments/payment-list";
import { PaymentSummaryCards } from "@/components/provider-payments/payment-summary-cards";
import {
  PAYMENT_STATUSES,
  PAYMENT_TABS,
} from "@/components/provider-payments/payment-tabs";
import { RequireAuth } from "@/components/shared/require-auth";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useTabParam } from "@/hooks/use-tab-param";

function ProviderPayments() {
  const [tab, setTab] = useTabParam(PAYMENT_STATUSES, "paid");

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Payments</h1>
      <PaymentSummaryCards />
      <Tabs
        value={tab}
        onValueChange={(value) => setTab(value as typeof tab)}
        className="gap-4"
      >
        <TabsList className="grid h-auto w-full grid-cols-3 gap-1 rounded-xl border bg-card p-1 sm:w-fit sm:min-w-96">
          {PAYMENT_TABS.map((item) => (
            <TabsTrigger
              key={item.value}
              value={item.value}
              className="h-10 rounded-lg text-sm font-medium data-[state=active]:bg-primary data-[state=active]:font-semibold data-[state=active]:text-primary-foreground data-[state=active]:shadow-none sm:text-base dark:data-[state=active]:bg-primary dark:data-[state=active]:text-primary-foreground"
            >
              {item.label}
            </TabsTrigger>
          ))}
        </TabsList>
        {PAYMENT_TABS.map((item) => (
          <TabsContent key={item.value} value={item.value}>
            <PaymentList status={item.value} />
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}

/** Earnings summary and the provider's payments: Paid / Pending / Refunded. */
export default function ProviderPaymentPage() {
  return (
    <RequireAuth>
      <ProviderPayments />
    </RequireAuth>
  );
}
