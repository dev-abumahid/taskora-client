import { filtersToJobQuery } from "@/components/services/service-filters";
import { ServicesFilterBar } from "@/components/services/services-filter-bar";
import { ServicesResults } from "@/components/services/services-results";
import { useServiceFilters } from "@/components/services/use-service-filters";
import { PageHeader } from "@/components/shared/page-header";

/** Explore Services, ported from old_flutter browse_services_page.dart. */
export default function ServicesPage() {
  const { filters, setFilters } = useServiceFilters();
  const query = filtersToJobQuery(filters);

  return (
    <div className="px-4 py-8 sm:px-6 lg:px-12 lg:py-12">
      <div className="mx-auto flex max-w-300 flex-col gap-6">
        <PageHeader
          title="Browse Services"
          subtitle="Tasks posted by people near you"
        />

        <div className="z-20 -mx-4 bg-background px-4 py-3 sm:-mx-6 sm:px-6 lg:sticky lg:top-0 lg:mx-0 lg:px-0">
          <ServicesFilterBar filters={filters} onChange={setFilters} />
        </div>

        {/* Remount on filter change so "View More" starts again at 9. */}
        <section
          aria-label="Results"
          className="flex flex-col gap-6"
          key={JSON.stringify(query)}
        >
          <ServicesResults query={query} />
        </section>
      </div>
    </div>
  );
}
