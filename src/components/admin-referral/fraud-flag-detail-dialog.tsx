import { CopyIdButton } from "@/components/admin-shared/copy-id-button";
import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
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
import type { T_admin_fraud_flag } from "@/types/admin-referral";
import { Gavel } from "lucide-react";
import { FlagAccountCard } from "./flag-account-card";
import { ruleLabel } from "./fraud-flag-options";
import { formatDateTime } from "./referral-date";
import { RiskBadge } from "./risk-badge";

type FraudFlagDetailDialogProps = {
  flag: T_admin_fraud_flag | null;
  onClose: () => void;
  onReview: (flag: T_admin_fraud_flag) => void;
};

const isResolved = (status: string) =>
  status === "cleared" || status === "confirmed";

/** Evidence behind a fraud flag and its review trail. */
export function FraudFlagDetailDialog({
  flag,
  onClose,
  onReview,
}: FraudFlagDetailDialogProps) {
  const resolved = flag ? isResolved(flag.status) : false;
  const references = flag
    ? [
        ["Referral Record ID", flag.referralId],
        ["Associated Reward ID", flag.rewardId],
      ].filter((entry): entry is [string, string] => Boolean(entry[1]))
    : [];

  return (
    <Dialog open={flag !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-3xl">
        <DialogHeader>
          <div className="flex flex-wrap items-center gap-2 pr-6">
            <DialogTitle>{flag && `${ruleLabel(flag.rule)} FLAG`}</DialogTitle>
            {flag && <UserStatusBadge status={flag.status} />}
          </div>
          <DialogDescription className="font-mono text-xs break-all">
            Flag ID: {flag?.id}
          </DialogDescription>
        </DialogHeader>

        {flag && (
          // min-w-0 lets the long ids truncate instead of widening the dialog grid.
          <div className="min-w-0 space-y-5">
            <dl className="grid grid-cols-1 gap-3 rounded-xl border bg-muted/40 p-3 sm:grid-cols-3">
              <div className="space-y-1">
                <dt className="text-xs text-muted-foreground">Risk Level</dt>
                <dd>
                  <RiskBadge level={flag.riskLevel} />
                </dd>
              </div>
              <div className="space-y-1">
                <dt className="text-xs text-muted-foreground">Rule Type</dt>
                <dd className="text-sm font-semibold text-foreground">
                  {formatSnakeCase(flag.rule) || "-"}
                </dd>
              </div>
              <div className="space-y-1">
                <dt className="text-xs text-muted-foreground">Detected At</dt>
                <dd className="text-sm font-semibold text-foreground">
                  {formatDateTime(flag.createdAt)}
                </dd>
              </div>
            </dl>

            <section className="space-y-3">
              <h3 className="text-sm font-semibold text-foreground">
                Matched Account Profiles
              </h3>
              <div className="grid gap-3 md:grid-cols-2">
                <FlagAccountCard title="Flagged User" user={flag.user} />
                <FlagAccountCard
                  title="Matched Account"
                  user={flag.relatedUser}
                />
              </div>
            </section>

            <section className="space-y-3">
              <h3 className="text-sm font-semibold text-foreground">
                Detection Evidence & References
              </h3>
              <div className="space-y-3 rounded-xl border p-4 text-sm">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="text-muted-foreground">Matched Fields:</span>
                  {flag.matchedFields.length ? (
                    flag.matchedFields.map((field) => (
                      <span
                        key={field}
                        className="rounded-md bg-destructive/10 px-2 py-0.5 text-xs font-semibold text-destructive"
                      >
                        {formatSnakeCase(field)}
                      </span>
                    ))
                  ) : (
                    <span className="font-medium text-foreground">
                      Identity Collision
                    </span>
                  )}
                </div>
                {references.map(([label, id]) => (
                  <p
                    key={label}
                    className="flex min-w-0 items-center gap-1 text-muted-foreground"
                  >
                    {label}:
                    <span
                      className="truncate font-mono text-xs text-foreground"
                      title={id}
                    >
                      {id}
                    </span>
                    <CopyIdButton id={id} label={`Copy ${label}`} />
                  </p>
                ))}
              </div>
            </section>

            <section className="space-y-3">
              <h3 className="text-sm font-semibold text-foreground">
                Investigation & Audit Trail
              </h3>
              <div className="space-y-1.5 rounded-xl border p-4 text-sm">
                <p className="font-semibold text-foreground">
                  Status:{" "}
                  {resolved ? flag.status.toUpperCase() : "PENDING REVIEW"}
                </p>
                {flag.reviewedBy && (
                  <p className="text-xs text-muted-foreground">
                    Reviewed by Admin ID:{" "}
                    <span className="font-mono">{flag.reviewedBy}</span>
                    {flag.reviewedAt && ` · ${formatDateTime(flag.reviewedAt)}`}
                  </p>
                )}
                <p className="text-muted-foreground">
                  Resolution Note:{" "}
                  <span className="text-foreground">
                    {flag.resolutionNote ||
                      (resolved
                        ? "No resolution note provided"
                        : "Awaiting investigation by an administrator.")}
                  </span>
                </p>
              </div>
            </section>
          </div>
        )}

        <DialogFooter>
          <DialogClose asChild>
            <Button type="button" variant="outline">
              Close
            </Button>
          </DialogClose>
          {flag && (
            <Button type="button" onClick={() => onReview(flag)}>
              <Gavel aria-hidden />
              {resolved ? "Update Review" : "Review & Resolve"}
            </Button>
          )}
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
