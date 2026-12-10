import { Input } from "@/components/ui/input";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { useGetReferredUsersQuery } from "@/redux/apis/wallet.api";
import { Search } from "lucide-react";
import { useState } from "react";
import { useForm, useWatch } from "react-hook-form";
import { DateRangeFilter } from "./date-range-filter";
import { toBounds, type T_date_range } from "./date-range";
import { FilterSelect } from "./filter-select";
import { HistoryDialogBody } from "./history-dialog";
import { ReferredUserItem } from "./referred-user-item";
import { REWARD_PROGRAMS, type T_reward_program } from "./reward-programs";
import {
  ALL,
  filterParam,
  REFERRED_DIALOG_LIMIT,
  REFERRED_STATUS_OPTIONS,
} from "./wallet-filters";

/** Everyone referred in a program: search, status and date filters, 20 per page. */
export function ReferredUsersDialogBody({
  program,
}: {
  program: T_reward_program;
}) {
  const noun = REWARD_PROGRAMS[program].referredNoun;
  const { register, control } = useForm({ defaultValues: { search: "" } });
  const search = useDebouncedValue(
    useWatch({ control, name: "search" }).trim(),
  );
  const [status, setStatus] = useState(ALL);
  const [range, setRange] = useState<T_date_range | null>(null);
  const [pageState, setPageState] = useState({ page: 1, search });
  // A new search term starts again from page 1.
  const page = pageState.search === search ? pageState.page : 1;
  const setPage = (next: number) => setPageState({ page: next, search });

  const { data, isLoading, isFetching, isError, refetch } =
    useGetReferredUsersQuery({
      program,
      page,
      limit: REFERRED_DIALOG_LIMIT,
      status: filterParam(status),
      search: search || undefined,
      ...toBounds(range),
    });
  const filtered = Boolean(search || status !== ALL || range);

  return (
    <HistoryDialogBody
      filters={
        <>
          <div className="relative w-full sm:flex-1">
            <Search
              aria-hidden
              className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
            />
            <Input
              type="search"
              aria-label={`Search referred ${noun}`}
              placeholder="Search by name or email..."
              className="pl-9"
              {...register("search")}
            />
          </div>
          <FilterSelect
            label="Status"
            value={status}
            options={REFERRED_STATUS_OPTIONS}
            onChange={(value) => {
              setStatus(value);
              setPage(1);
            }}
          />
          <DateRangeFilter
            value={range}
            onChange={(value) => {
              setRange(value);
              setPage(1);
            }}
          />
        </>
      }
      isLoading={isLoading}
      isFetching={isFetching}
      isError={isError}
      isEmpty={!data?.items.length}
      onRetry={refetch}
      errorMessage={`Failed to load referred ${noun}.`}
      emptyMessage={
        filtered
          ? "No referred users found. Try adjusting your search, status, or date filter."
          : "No referred users found. Share your referral link with friends to get started!"
      }
      page={page}
      totalPages={data?.totalPages ?? 1}
      onPageChange={setPage}
    >
      {data?.items.map((user) => (
        <ReferredUserItem key={user.id} user={user} />
      ))}
    </HistoryDialogBody>
  );
}
