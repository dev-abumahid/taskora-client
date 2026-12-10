import { PaymentFilters } from "@/components/admin-payments/payment-filters";
import { PaymentSummaryCards } from "@/components/admin-payments/payment-summary-cards";
import { PaymentsTable } from "@/components/admin-payments/payments-table";
import { usePaymentFilters } from "@/components/admin-payments/use-payment-filters";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { useGetAdminPaymentsQuery } from "@/redux/apis/admin.api";

/** Platform payment totals and the filterable transaction history. */
export default function AdminPaymentsManagementPage() {
  const { query, update, reset, hasFilters } = usePaymentFilters();
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAdminPaymentsQuery(query);
  const list = data?.data;
  const payments = list?.items ?? [];

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Payments</h1>
        <p className="text-sm text-muted-foreground">
          Platform earnings, refunds and every transaction.
        </p>
      </div>

      <PaymentSummaryCards />

      <section className="flex flex-col gap-4" aria-labelledby="transactions">
        <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
          <h2
            id="transactions"
            className="text-lg font-semibold text-foreground"
          >
            Transaction History
          </h2>
          <PaymentFilters
            query={query}
            onChange={update}
            onReset={reset}
            canReset={hasFilters}
          />
        </div>

        <UserListCard
          isLoading={isLoading}
          isFetching={isFetching}
          isError={isError && !list}
          isEmpty={payments.length === 0}
          onRetry={refetch}
          errorMessage="We couldn't load the transactions."
          emptyMessage={
            hasFilters
              ? "No transactions match your filters."
              : "No transactions yet."
          }
          pagination={list}
          onPageChange={(page) => update({ page })}
        >
          <PaymentsTable payments={payments} />
        </UserListCard>
      </section>
    </div>
  );
}
