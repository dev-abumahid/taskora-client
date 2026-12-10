import type { T_admin_user_status_filter } from "@/types/admin";
import { UserSearchField } from "./user-search-field";
import { UserStatusFilter } from "./user-status-filter";

type UserListToolbarProps = {
  search: string;
  status: T_admin_user_status_filter;
  onSearch: (search: string) => void;
  onStatusChange: (status: T_admin_user_status_filter) => void;
  searchLabel: string;
};

/** Search box and status filter above an admin user table. */
export function UserListToolbar({
  search,
  status,
  onSearch,
  onStatusChange,
  searchLabel,
}: UserListToolbarProps) {
  return (
    <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <UserSearchField
        defaultValue={search}
        onSearch={onSearch}
        label={searchLabel}
      />
      <UserStatusFilter value={status} onChange={onStatusChange} />
    </div>
  );
}
