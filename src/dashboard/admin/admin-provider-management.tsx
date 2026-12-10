import { ProviderDetailDialog } from "@/components/admin-providers/provider-detail-dialog";
import { ProvidersTable } from "@/components/admin-providers/providers-table";
import { useAdminUserFilters } from "@/components/admin-users/use-admin-user-filters";
import { UserListCard } from "@/components/admin-users/user-list-card";
import { UserListToolbar } from "@/components/admin-users/user-list-toolbar";
import {
  UserStatusDialog,
  type StatusChangeTarget,
} from "@/components/admin-users/user-status-dialog";
import { useGetAdminProvidersQuery } from "@/redux/apis/admin.api";
import { useState } from "react";

/** Admin list of providers: search, filter by status, view, (de)activate. */
export default function AdminProviderManagementPage() {
  const { query, search, status, update } = useAdminUserFilters();
  const { data, isLoading, isFetching, isError, refetch } =
    useGetAdminProvidersQuery(query);
  const [viewId, setViewId] = useState<string | null>(null);
  const [statusTarget, setStatusTarget] = useState<StatusChangeTarget | null>(
    null,
  );

  const list = data?.data;
  const providers = list?.items ?? [];
  const filtered = Boolean(search) || status !== "all";

  return (
    <div className="flex flex-col gap-6 py-4 lg:py-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Providers</h1>
        <p className="text-sm text-muted-foreground">
          {list ? `${list.total} providers. ` : ""}Search, review and manage
          provider accounts.
        </p>
      </div>

      <UserListToolbar
        search={search}
        status={status}
        onSearch={(next) => update({ search: next })}
        onStatusChange={(next) => update({ status: next })}
        searchLabel="Search providers"
      />

      <UserListCard
        isLoading={isLoading}
        isFetching={isFetching}
        isError={isError && !list}
        isEmpty={providers.length === 0}
        onRetry={refetch}
        errorMessage="We couldn't load the providers."
        emptyMessage={
          filtered ? "No providers match your filters." : "No providers found."
        }
        pagination={list}
        onPageChange={(page) => update({ page })}
      >
        <ProvidersTable
          providers={providers}
          onView={(provider) => setViewId(provider.id)}
          onToggleStatus={(provider) =>
            setStatusTarget({
              id: provider.id,
              name: provider.name || "User",
              isActive: provider.status === "active",
            })
          }
        />
      </UserListCard>

      <ProviderDetailDialog
        providerId={viewId}
        onClose={() => setViewId(null)}
      />
      <UserStatusDialog
        target={statusTarget}
        onClose={() => setStatusTarget(null)}
      />
    </div>
  );
}
