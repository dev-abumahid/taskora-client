import { UserDetailItem } from "@/components/admin-users/user-detail-item";
import { UserRecentActivity } from "@/components/admin-users/user-recent-activity";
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
import { formatDate } from "@/lib/format";
import { useGetAdminSeekerDetailQuery } from "@/redux/apis/admin.api";
import type { T_admin_seeker_detail } from "@/types/admin";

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
  return (
    <div className="space-y-3">
      <dl className="grid gap-3 sm:grid-cols-2">
        <UserDetailItem label="Email">
          <span className="break-all">{seeker.email}</span>
        </UserDetailItem>
        <UserDetailItem label="Status">
          <UserStatusBadge status={seeker.status} />
        </UserDetailItem>
        <UserDetailItem label="Total Jobs">{seeker.totalJobs}</UserDetailItem>
        <UserDetailItem label="Joined">
          {formatDate(seeker.joinedAt)}
        </UserDetailItem>
        <UserDetailItem label="Phone">{seeker.phone || "N/A"}</UserDetailItem>
      </dl>
      <UserRecentActivity activity={seeker.recentActivity ?? []} />
    </div>
  );
}
