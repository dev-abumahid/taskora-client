import { formatCurrency } from "@/lib/format";
import type { T_service_detail } from "@/types/seeker";
import { budgetStatusOf } from "./service-details-utils";

type BudgetStatusProps = {
  service: T_service_detail;
};

/** Top bid or accepted offer, with what it is. */
export function BudgetStatus({ service }: BudgetStatusProps) {
  const status = budgetStatusOf(service);
  if (!status) return null;

  return (
    <div className="flex items-center justify-between gap-2 lg:flex-col lg:items-start lg:justify-start lg:gap-0">
      <span className="text-sm text-muted-foreground lg:order-2">
        {status.label}
      </span>
      {status.price !== null && (
        <span className="text-lg font-semibold text-primary lg:order-1">
          {formatCurrency(status.price, service.currency)}
        </span>
      )}
    </div>
  );
}
