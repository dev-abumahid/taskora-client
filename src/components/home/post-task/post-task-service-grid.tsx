import { Skeleton } from "@/components/ui/skeleton";
import {
  FEATURED_CATEGORY_QUERY,
  useGetAllPublicCategoryQuery,
} from "@/redux/apis/category.api";
import { FALLBACK_SERVICES, toPostTaskService } from "./post-task-data";
import { PostTaskServiceCard } from "./post-task-service-card";

const GRID_CLASS = "grid gap-4 sm:grid-cols-2";

/** First six featured categories, or built-in examples if there are none. */
export function PostTaskServiceGrid() {
  const { data, isLoading } = useGetAllPublicCategoryQuery(
    FEATURED_CATEGORY_QUERY,
  );

  if (isLoading) {
    return (
      <div className={GRID_CLASS} aria-busy="true">
        {Array.from({ length: 6 }, (_, index) => (
          <Skeleton key={index} className="h-28 rounded-xl" />
        ))}
      </div>
    );
  }

  const categories = data?.data ?? [];
  const services = categories.length
    ? categories.slice(0, 6).map(toPostTaskService)
    : FALLBACK_SERVICES;

  return (
    <ul className={GRID_CLASS}>
      {services.map((service) => (
        <li key={service.id || service.title}>
          <PostTaskServiceCard service={service} />
        </li>
      ))}
    </ul>
  );
}
