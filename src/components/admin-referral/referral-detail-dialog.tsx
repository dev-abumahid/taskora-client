import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { UserDetailItem } from "@/components/admin-users/user-detail-item";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { formatSnakeCase } from "@/lib/format";
import { useGetAdminReferralQuery } from "@/redux/apis/admin-referral.api";
import type { T_admin_referral } from "@/types/admin-referral";
import { CircleAlert } from "lucide-react";
import { formatDateTime } from "./referral-date";
import { ReferralPartyCard } from "./referral-party-card";

type ReferralDetailDialogProps = {
  /** The row clicked; shown at once, then refreshed from the API. */
  referral: T_admin_referral | null;
  onClose: () => void;
};

/** Both parties of a referral and its code, channel, dates and outcome. */
export function ReferralDetailDialog({
  referral: row,
  onClose,
}: ReferralDetailDialogProps) {
  const { data } = useGetAdminReferralQuery(row?.id ?? "", { skip: !row });
  const referral = data && data.id === row?.id ? data : row;

  const metrics = referral
    ? [
        { label: "Referral Code", value: referral.referralCode || "-" },
        { label: "Source", value: referral.source.toUpperCase() },
        {
          label: "Registered",
          value: formatDateTime(referral.registeredAt ?? referral.createdAt),
        },
        {
          label: "Qualified",
          value: formatDateTime(referral.qualifiedAt, "Pending Task"),
        },
      ]
    : [];

  const details: [string, string][] = referral
    ? [
        ["Referral Code Used", referral.referralCode || "-"],
        ["Referral Channel", formatSnakeCase(referral.source)],
        [
          "Referrer Role",
          formatSnakeCase(referral.referrerRole ?? referral.referrer?.role) ||
            "N/A",
        ],
        [
          "Referred Role",
          formatSnakeCase(referral.referredRole ?? referral.referred?.role) ||
            "N/A",
        ],
        ["Created Timestamp", formatDateTime(referral.createdAt)],
        ["Last Updated", formatDateTime(referral.updatedAt)],
      ]
    : [];

  return (
    <Dialog open={row !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-3xl">
        <DialogHeader>
          <div className="flex flex-wrap items-center gap-2">
            <DialogTitle>Referral Connection Detail</DialogTitle>
            {referral && <UserStatusBadge status={referral.status} />}
          </div>
          <DialogDescription className="font-mono text-xs break-all">
            Record ID: {referral?.id}
          </DialogDescription>
        </DialogHeader>

        {referral && (
          <div className="space-y-5">
            <dl className="grid grid-cols-2 divide-border rounded-xl border bg-muted/40 sm:grid-cols-4 sm:divide-x">
              {metrics.map((metric) => (
                <div key={metric.label} className="space-y-0.5 p-3">
                  <dt className="text-xs text-muted-foreground">
                    {metric.label}
                  </dt>
                  <dd className="text-sm font-semibold break-words text-foreground">
                    {metric.value}
                  </dd>
                </div>
              ))}
            </dl>

            {referral.status === "rejected" && referral.rejectionReason && (
              <div
                role="note"
                className="flex gap-2 rounded-lg border border-destructive/30 bg-destructive/10 p-3 text-sm"
              >
                <CircleAlert
                  className="mt-0.5 size-4 shrink-0 text-destructive"
                  aria-hidden
                />
                <div>
                  <p className="font-semibold text-destructive">
                    Referral Rejected / Disqualified
                  </p>
                  <p className="text-foreground">{referral.rejectionReason}</p>
                </div>
              </div>
            )}

            <section className="space-y-3">
              <h3 className="text-sm font-semibold text-foreground">
                Referral Parties Comparison
              </h3>
              <div className="grid gap-3 md:grid-cols-2">
                <ReferralPartyCard
                  title="Referrer (Inviter)"
                  party={referral.referrer}
                  role={referral.referrerRole}
                />
                <ReferralPartyCard
                  title="Referred (New User)"
                  party={referral.referred}
                  role={referral.referredRole}
                />
              </div>
            </section>

            <section className="space-y-3">
              <h3 className="text-sm font-semibold text-foreground">
                Referral Details
              </h3>
              <dl className="grid gap-3 sm:grid-cols-2">
                {details.map(([label, value]) => (
                  <UserDetailItem key={label} label={label}>
                    {value}
                  </UserDetailItem>
                ))}
              </dl>
            </section>
          </div>
        )}

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              Close
            </Button>
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
