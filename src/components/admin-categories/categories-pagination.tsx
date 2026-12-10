import { PageSizePagination } from "@/components/admin-shared/page-size-pagination";
import type { T_admin_categories_page } from "@/types/admin-category";

type CategoriesPaginationProps = {
  list: T_admin_categories_page;
  limit: number;
  disabled: boolean;
  onPageChange: (page: number) => void;
  onLimitChange: (limit: number) => void;
};

/** Pager of the category list; the total is only known for paged responses. */
export function CategoriesPagination({
  list,
  limit,
  ...props
}: CategoriesPaginationProps) {
  return (
    <PageSizePagination
      page={list.page}
      totalPages={list.totalPages}
      shown={list.items.length}
      total={list.hasExactTotal ? list.total : undefined}
      hasMore={list.hasMore}
      limit={limit}
      noun="categories"
      {...props}
    />
  );
}
