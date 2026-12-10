import { FeedFilterBar } from "@/components/provider-feed/feed-filter-bar";
import { useFeedFilters } from "@/components/provider-feed/use-feed-filters";
import { CountTabs } from "@/components/provider-jobs/count-tabs";
import { RequestList } from "@/components/seeker-requests/request-list";
import { REQUEST_TABS } from "@/components/seeker-requests/request-tabs";
import { useTabParam } from "@/hooks/use-tab-param";
import { useGetMyRequestCountsQuery } from "@/redux/apis/seeker.api";

const REQUEST_STATUSES = REQUEST_TABS.map((tab) => tab.value);

/** Services the seeker posted: Requested / In Progress / Completed / Cancelled. */
export default function SeekerRequestedServicesPage() {
  const [status, setStatus] = useTabParam(REQUEST_STATUSES, "requested");
  const { query, setQuery, clearAll } = useFeedFilters();
  const { data: counts } = useGetMyRequestCountsQuery();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">Requested Services</h1>
      <CountTabs
        tabs={REQUEST_TABS}
        value={status}
        onValueChange={setStatus}
        counts={counts?.data}
        listClassName="grid grid-cols-2 sm:flex"
        toolbar={
          <FeedFilterBar
            query={query}
            onChange={setQuery}
            onClearAll={clearAll}
            label="Filter requested services"
            showPrice={false}
          />
        }
        renderTab={(tab) => <RequestList status={tab} filters={query} />}
      />
    </div>
  );
}
