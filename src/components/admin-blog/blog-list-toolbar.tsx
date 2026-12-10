import { UserSearchField } from "@/components/admin-users/user-search-field";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";

type BlogListToolbarProps = {
  search: string;
  total?: number;
  onSearch: (search: string) => void;
};

/** "Published articles" / "Search results" with the count and title search. */
export function BlogListToolbar({
  search,
  total,
  onSearch,
}: BlogListToolbarProps) {
  return (
    <div className="flex flex-col gap-3 p-4 sm:px-6 md:flex-row md:items-center md:justify-between">
      <div className="flex flex-wrap items-center gap-2">
        <h2 className="text-lg font-semibold text-foreground">
          {search ? "Search results" : "Published articles"}
        </h2>
        {total !== undefined && <Badge variant="secondary">{total}</Badge>}
        {search && (
          <Button
            type="button"
            variant="link"
            size="sm"
            className="h-auto px-1"
            onClick={() => onSearch("")}
          >
            Clear search
          </Button>
        )}
      </div>
      <UserSearchField
        defaultValue={search}
        onSearch={onSearch}
        label="Search articles by title"
        placeholder="Search by title"
      />
    </div>
  );
}
