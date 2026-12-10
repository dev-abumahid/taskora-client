import { CategoriesHeader } from "@/components/admin-categories/categories-header";
import { CategoriesPagination } from "@/components/admin-categories/categories-pagination";
import { CategoriesTable } from "@/components/admin-categories/categories-table";
import { CategoryDetailDialog } from "@/components/admin-categories/category-detail-dialog";
import {
  CategoryFormDialog,
  type CategoryFormTarget,
} from "@/components/admin-categories/category-form-dialog";
import { DeleteCategoryDialog } from "@/components/admin-categories/delete-category-dialog";
import { useCategoryFilters } from "@/components/admin-categories/use-category-filters";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { useGetAdminCategoriesQuery } from "@/redux/apis/admin-category.api";
import type { T_admin_category } from "@/types/admin-category";
import { useState } from "react";

/** Searchable category list with view, add, edit and delete. */
export default function AdminCategoriesManagementPage() {
  const { query, search, update } = useCategoryFilters();
  const {
    data: list,
    isLoading,
    isFetching,
    isError,
    refetch,
  } = useGetAdminCategoriesQuery(query);
  const categories = list?.items ?? [];

  const [viewId, setViewId] = useState<string | null>(null);
  const [formTarget, setFormTarget] = useState<CategoryFormTarget>(null);
  const [deleting, setDeleting] = useState<T_admin_category | null>(null);

  // Deleting the last row of a later page steps back a page.
  const onDeleted = () => {
    if (categories.length === 1 && query.page > 1) {
      update({ page: query.page - 1 });
    }
  };

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <CategoriesHeader
        search={search}
        onSearch={(value) => update({ search: value })}
        onRefresh={() => void refetch()}
        isRefreshing={isFetching}
        onAdd={() => setFormTarget("new")}
      />

      <UserListCard
        isLoading={isLoading}
        isFetching={isFetching}
        isError={isError && !list}
        isEmpty={categories.length === 0}
        onRetry={refetch}
        errorMessage="We couldn't load the categories."
        emptyMessage={
          search
            ? `No categories found matching "${search}".`
            : query.page > 1
              ? "No more categories."
              : "No categories available yet."
        }
        footer={
          list && (
            <CategoriesPagination
              list={list}
              limit={query.limit}
              disabled={isFetching}
              onPageChange={(page) => update({ page })}
              onLimitChange={(limit) => update({ limit })}
            />
          )
        }
      >
        <CategoriesTable
          categories={categories}
          onView={(category) => setViewId(category.id)}
          onEdit={setFormTarget}
          onDelete={setDeleting}
        />
      </UserListCard>

      <CategoryDetailDialog
        categoryId={viewId}
        onClose={() => setViewId(null)}
      />
      <CategoryFormDialog
        target={formTarget}
        onClose={() => setFormTarget(null)}
      />
      <DeleteCategoryDialog
        category={deleting}
        onClose={() => setDeleting(null)}
        onDeleted={onDeleted}
      />
    </div>
  );
}
