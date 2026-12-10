import type {
  T_admin_user_status_filter,
  T_admin_users_query,
} from "@/types/admin";
import { useSearchParams } from "react-router";

const STATUS_FILTERS: T_admin_user_status_filter[] = [
  "all",
  "active",
  "inactive",
];

type FilterUpdate = {
  page?: number;
  search?: string;
  status?: T_admin_user_status_filter;
};

/** Page, search and status of an admin user list, kept in the URL. */
export function useAdminUserFilters() {
  const [params, setParams] = useSearchParams();

  const page = Math.max(Number(params.get("page")) || 1, 1);
  const search = params.get("search") ?? "";
  const status =
    STATUS_FILTERS.find((value) => value === params.get("status")) ?? "all";

  const query: T_admin_users_query = {
    page,
    search: search || undefined,
    isActive: status === "all" ? undefined : status === "active",
  };

  /** Changing search or status goes back to page 1. */
  const update = (next: FilterUpdate) =>
    setParams(
      (current) => {
        const result = new URLSearchParams(current);
        const entries = {
          page: next.page ?? 1,
          search: next.search ?? search,
          status: next.status ?? status,
        };
        if (entries.page > 1) result.set("page", String(entries.page));
        else result.delete("page");
        if (entries.search) result.set("search", entries.search);
        else result.delete("search");
        if (entries.status !== "all") result.set("status", entries.status);
        else result.delete("status");
        return result;
      },
      { replace: true },
    );

  return { query, search, status, update };
}
