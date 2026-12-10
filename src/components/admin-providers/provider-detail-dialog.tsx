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
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDate, formatMoney } from "@/lib/format";
import { useGetAdminProviderDetailQuery } from "@/redux/apis/admin.api";
import { PATHS } from "@/routes/paths";
import { ShieldCheck } from "lucide-react";
import { Link } from "react-router";
import type { T_admin_provider_detail } from "@/types/admin";
import { ProviderRating } from "./provider-rating";

type ProviderDetailDialogProps = {
  /** Provider to show; `null` closes the dialog. */
  providerId: string | null;
  onClose: () => void;
};

/** A provider's contact details, rating, earnings, statuses and activity. */
export function ProviderDetailDialog({
  providerId,
  onClose,
}: ProviderDetailDialogProps) {
  const { data, isFetching, isError, refetch } = useGetAdminProviderDetailQuery(
    providerId ?? "",
    { skip: !providerId },
  );
  const provider = data?.data;

  return (
    <Dialog
      open={providerId !== null}
      onOpenChange={(open) => !open && onClose()}
    >
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>
            {isFetching ? "Provider details" : provider?.name || "N/A"}
          </DialogTitle>
          <DialogDescription className="sr-only">
            Provider account details and recent activity
          </DialogDescription>
        </DialogHeader>
        <QueryState
          isLoading={isFetching}
          isError={isError}
          isEmpty={!provider}
          onRetry={refetch}
          loading={
            <div className="grid gap-3 sm:grid-cols-2" aria-busy="true">
              {Array.from({ length: 8 }, (_, index) => (
                <Skeleton key={index} className="h-18 rounded-lg" />
              ))}
            </div>
          }
          errorMessage="We couldn't load this provider's details."
          emptyMessage="No details found for this provider."
        >
          {provider && <ProviderDetails provider={provider} />}
        </QueryState>
      </DialogContent>
    </Dialog>
  );
}

function ProviderDetails({ provider }: { provider: T_admin_provider_detail }) {
  return (
    <div className="space-y-3">
      <dl className="grid gap-3 sm:grid-cols-2">
        <UserDetailItem label="Email">
          <span className="break-all">{provider.email || "N/A"}</span>
        </UserDetailItem>
        <UserDetailItem label="Phone">{provider.phone || "N/A"}</UserDetailItem>
        <UserDetailItem label="Category">
          {provider.category || "N/A"}
        </UserDetailItem>
        <UserDetailItem label="Joined">
          {formatDate(provider.joinedAt)}
        </UserDetailItem>
        <UserDetailItem label="Rating">
          <ProviderRating rating={provider.rating} />
        </UserDetailItem>
        <UserDetailItem label="Verification">
          <UserStatusBadge status={provider.verificationStatus} />
        </UserDetailItem>
        <UserDetailItem label="Status">
          <UserStatusBadge status={provider.status} />
        </UserDetailItem>
        <UserDetailItem label="Earnings">
          {formatMoney(provider.totalEarnings, provider.currency)}
        </UserDetailItem>
      </dl>
      <UserRecentActivity activity={provider.recentActivity ?? []} />
      <div className="flex justify-center pt-1">
        <Button asChild className="w-full sm:w-auto">
          <Link to={PATHS.adminVerificationDetails(provider.id)}>
            <ShieldCheck aria-hidden />
            View Verification Details
          </Link>
        </Button>
      </div>
    </div>
  );
}
