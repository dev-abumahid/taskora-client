import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { QueryState } from "@/components/shared/query-state";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDate, formatSnakeCase } from "@/lib/format";
import { useGetAdminSeekerDetailQuery } from "@/redux/apis/admin.api";
import type { T_admin_seeker_detail } from "@/types/admin";
import type { ReactNode } from "react";

type SeekerDetailDialogProps = {
  /** Seeker to show; `null` closes the dialog. */
  seekerId: string | null;
  onClose: () => void;
};

/** A seeker's contact details, job count and recent activity. */
export function SeekerDetailDialog({
  seekerId,
  onClose,
}: SeekerDetailDialogProps) {
  const { data, isFetching, isError, refetch } = useGetAdminSeekerDetailQuery(
    seekerId ?? "",
    { skip: !seekerId },
  );
  const seeker = data?.data;

  return (
    <Dialog
      open={seekerId !== null}
      onOpenChange={(open) => !open && onClose()}
    >
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>
            {isFetching ? "Seeker details" : seeker?.name}
          </DialogTitle>
          <DialogDescription className="sr-only">
            Seeker account details and recent activity
          </DialogDescription>
        </DialogHeader>
        <QueryState
          isLoading={isFetching}
          isError={isError}
          isEmpty={!seeker}
          onRetry={refetch}
          loading={
            <div className="grid gap-3 sm:grid-cols-2" aria-busy="true">
              {Array.from({ length: 5 }, (_, index) => (
                <Skeleton key={index} className="h-18 rounded-lg" />
              ))}
            </div>
          }
          errorMessage="We couldn't load this seeker's details."
          emptyMessage="No details found for this seeker."
        >
          {seeker && <SeekerDetails seeker={seeker} />}
        </QueryState>
      </DialogContent>
    </Dialog>
  );
}

function SeekerDetails({ seeker }: { seeker: T_admin_seeker_detail }) {
  const activity = seeker.recentActivity ?? [];

  return (
    <div className="space-y-3">
      <dl className="grid gap-3 sm:grid-cols-2">
        <DetailItem label="Email">
          <span className="break-all">{seeker.email}</span>
        </DetailItem>
        <DetailItem label="Status">
          <UserStatusBadge status={seeker.status} />
        </DetailItem>
        <DetailItem label="Total Jobs">{seeker.totalJobs}</DetailItem>
        <DetailItem label="Joined">{formatDate(seeker.joinedAt)}</DetailItem>
        <DetailItem label="Phone">{seeker.phone || "N/A"}</DetailItem>
      </dl>

      <div className="rounded-lg bg-muted/50 p-4">
        <h3 className="text-sm text-muted-foreground">Recent Activity</h3>
        {activity.length === 0 ? (
          <p className="mt-2 text-sm font-medium text-foreground">
            No recent activity recorded
          </p>
        ) : (
          <ul className="mt-2 space-y-1.5 text-sm text-foreground">
            {activity.map((item, index) => (
              <li key={`${item.type}-${index}`}>
                <span className="font-semibold">
                  {formatSnakeCase(item.type)}:
                </span>{" "}
                {item.title}
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}

function DetailItem({
  label,
  children,
}: {
  label: string;
  children: ReactNode;
}) {
  return (
    <div className="rounded-lg bg-muted/50 p-4">
      <dt className="text-sm text-muted-foreground">{label}</dt>
      <dd className="mt-2 text-base font-medium text-foreground">{children}</dd>
    </div>
  );
}
