import { CountTabs } from "@/components/provider-jobs/count-tabs";
import { FeedFilterBar } from "@/components/provider-feed/feed-filter-bar";
import { useFeedFilters } from "@/components/provider-feed/use-feed-filters";
import { ServiceList } from "@/components/provider-services/service-list";
import { SERVICE_TABS } from "@/components/provider-services/service-tabs";
import { RequireAuth } from "@/components/shared/require-auth";
import { useTabParam } from "@/hooks/use-tab-param";
import { useGetMyServiceCountsQuery } from "@/redux/apis/provider.api";

const SERVICE_STATUSES = SERVICE_TABS.map((tab) => tab.value);

function ProviderMyServices() {
  const [status, setStatus] = useTabParam(SERVICE_STATUSES, "to_do");
  const { query, setQuery, clearAll } = useFeedFilters();
  const { data: counts } = useGetMyServiceCountsQuery();

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <h1 className="text-2xl font-bold text-foreground">My Services</h1>
      <CountTabs
        tabs={SERVICE_TABS}
        value={status}
        onValueChange={setStatus}
        counts={counts?.data}
        listClassName="grid grid-cols-2 sm:flex"
        toolbar={
          <FeedFilterBar
            query={query}
            onChange={setQuery}
            onClearAll={clearAll}
          />
        }
        renderTab={(tab) => <ServiceList status={tab} filters={query} />}
      />
    </div>
  );
}

/** Jobs the provider was hired for: To Do / In Progress / Completed / Cancelled. */
export default function ProviderMyServicePage() {
  return (
    <RequireAuth>
      <ProviderMyServices />
    </RequireAuth>
  );
}
