import { SeekerDetailDialog } from "@/components/admin-seekers/seeker-detail-dialog";
import { SeekersTable } from "@/components/admin-seekers/seekers-table";
import { useAdminUserFilters } from "@/components/admin-users/use-admin-user-filters";
import { UserListToolbar } from "@/components/admin-users/user-list-toolbar";
import {
  UserStatusDialog,
  type StatusChangeTarget,
} from "@/components/admin-users/user-status-dialog";
import { PaginationBar } from "@/components/provider-referrals/pagination-bar";
import { QueryState } from "@/components/shared/query-state";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetAdminSeekersQuery } from "@/redux/apis/admin.api";
import { useState } from "react";

/** Admin list of seekers: search, filter by status, view, (de)activate. */
export default function AdminSeekerManagementPage() {
  const { query, search, status, update } = useAdminUserFilters();
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAdminSeekersQuery(query);
  const [viewId, setViewId] = useState<string | null>(null);
  const [statusTarget, setStatusTarget] = useState<StatusChangeTarget | null>(
    null,
  );

  const list = data?.data;
  const seekers = list?.items ?? [];
  const filtered = Boolean(search) || status !== "all";

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Seekers</h1>
        <p className="text-sm text-muted-foreground">
          {list ? `${list.total} seekers. ` : ""}Search, review and manage
          seeker accounts.
        </p>
      </div>

      <UserListToolbar
        search={search}
        status={status}
        onSearch={(next) => update({ search: next })}
        onStatusChange={(next) => update({ status: next })}
        searchLabel="Search seekers"
      />

      <div className="overflow-hidden rounded-xl border bg-card shadow-xs">
        <QueryState
          isLoading={isLoading}
          isError={isError && !list}
          isEmpty={seekers.length === 0}
          onRetry={refetch}
          loading={
            <div className="space-y-3 p-4" aria-busy="true">
              {Array.from({ length: 6 }, (_, index) => (
                <Skeleton key={index} className="h-12 rounded-lg" />
              ))}
            </div>
          }
          errorMessage="We couldn't load the seekers."
          emptyMessage={
            filtered ? "No seekers match your filters." : "No seekers found."
          }
        >
          <div
            aria-busy={isFetching}
            className={isFetching ? "opacity-60 transition-opacity" : ""}
          >
            <SeekersTable
              seekers={seekers}
              onView={(seeker) => setViewId(seeker.id)}
              onToggleStatus={(seeker) =>
                setStatusTarget({
                  id: seeker.id,
                  name: seeker.name || "N/A",
                  isActive: seeker.status === "active",
                })
              }
            />
          </div>
        </QueryState>
        {list && (
          <PaginationBar
            page={list.page}
            totalPages={list.totalPages}
            onPageChange={(page) => update({ page })}
            disabled={isFetching}
          />
        )}
      </div>

      <SeekerDetailDialog seekerId={viewId} onClose={() => setViewId(null)} />
      <UserStatusDialog
        target={statusTarget}
        onClose={() => setStatusTarget(null)}
      />
    </div>
  );
}
