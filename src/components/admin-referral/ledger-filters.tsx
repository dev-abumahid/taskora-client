import { UserSearchField } from "@/components/admin-users/user-search-field";
import { DateRangeFilter } from "@/components/provider-referrals/date-range-filter";
import type { T_date_range } from "@/components/provider-referrals/date-range";
import { FilterSelect } from "@/components/provider-referrals/filter-select";
import {
  ALL,
  type T_filter_option,
} from "@/components/provider-referrals/wallet-filters";
import { Button } from "@/components/ui/button";
import { FilterX } from "lucide-react";

export type T_ledger_select = {
  label: string;
  value: string | undefined;
  options: T_filter_option[];
  onChange: (value: string) => void;
};

type LedgerFiltersProps = {
  search: string;
  searchLabel: string;
  searchPlaceholder: string;
  onSearch: (search: string) => void;
  selects: T_ledger_select[];
  /** Leave out for lists the API can't filter by date. */
  range?: T_date_range | null;
  onRange?: (range: T_date_range | null) => void;
  hasFilters: boolean;
  onReset: () => void;
};

/** Search, select filters, an optional date range and Reset above a ledger. */
export function LedgerFilters({
  search,
  searchLabel,
  searchPlaceholder,
  onSearch,
  selects,
  range,
  onRange,
  hasFilters,
  onReset,
}: LedgerFiltersProps) {
  return (
    <div className="flex flex-col gap-3 rounded-xl border bg-card p-3 shadow-xs lg:flex-row lg:flex-wrap lg:items-center">
      <UserSearchField
        defaultValue={search}
        onSearch={onSearch}
        label={searchLabel}
        placeholder={searchPlaceholder}
      />
      <div className="grid gap-2 sm:flex sm:flex-wrap sm:items-center">
        {selects.map((select) => (
          <FilterSelect
            key={select.label}
            label={select.label}
            value={select.value ?? ALL}
            options={select.options}
            onChange={select.onChange}
          />
        ))}
        {onRange && (
          <DateRangeFilter value={range ?? null} onChange={onRange} />
        )}
        {hasFilters && (
          <Button
            type="button"
            variant="ghost"
            className="text-muted-foreground"
            onClick={onReset}
          >
            <FilterX aria-hidden />
            Reset
          </Button>
        )}
      </div>
    </div>
  );
}
