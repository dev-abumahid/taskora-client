import { UserSearchField } from "@/components/admin-users/user-search-field";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { Plus, RefreshCw } from "lucide-react";

type CategoriesHeaderProps = {
  search: string;
  onSearch: (search: string) => void;
  onRefresh: () => void;
  isRefreshing: boolean;
  onAdd: () => void;
};

/** Title, search, refresh and "Add Category". */
export function CategoriesHeader({
  search,
  onSearch,
  onRefresh,
  isRefreshing,
  onAdd,
}: CategoriesHeaderProps) {
  return (
    <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Categories</h1>
        <p className="text-sm text-muted-foreground">
          Manage service categories, their skills and media.
        </p>
      </div>
      <div className="flex flex-col gap-2 sm:flex-row sm:items-center">
        <UserSearchField
          defaultValue={search}
          onSearch={onSearch}
          label="Search categories"
          placeholder="Search categories..."
        />
        <div className="flex gap-2">
          <Button
            type="button"
            variant="outline"
            size="icon-lg"
            aria-label="Refresh categories"
            title="Refresh"
            className="shrink-0 bg-card"
            disabled={isRefreshing}
            onClick={onRefresh}
          >
            <RefreshCw className={cn(isRefreshing && "animate-spin")} />
          </Button>
          <Button type="button" size="lg" className="flex-1" onClick={onAdd}>
            <Plus aria-hidden />
            Add Category
          </Button>
        </div>
      </div>
    </div>
  );
}
