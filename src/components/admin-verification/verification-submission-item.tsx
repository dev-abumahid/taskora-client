import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import { formatDate } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type {
  T_verification_status,
  T_verification_submission,
} from "@/types/admin";
import { Eye } from "lucide-react";
import { Link } from "react-router";

type VerificationSubmissionItemProps = {
  submission: T_verification_submission;
  /** The tab it is listed under; the list API returns no status. */
  status: T_verification_status;
};

/** Provider initials, name, category and date; opens the verification details. */
export function VerificationSubmissionItem({
  submission,
  status,
}: VerificationSubmissionItemProps) {
  const name = submission.name?.trim() || "Unknown";
  const initials = name
    .split(/\s+/)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase() ?? "")
    .join("");
  const subtitle = [
    submission.categories[0],
    submission.submissionDate &&
      `Submitted on ${formatDate(submission.submissionDate)}`,
  ]
    .filter(Boolean)
    .join(" · ");

  return (
    <Link
      to={PATHS.adminVerificationDetails(submission.id)}
      className="flex items-center gap-3 rounded-xl border bg-card p-4 shadow-xs transition-colors outline-none hover:border-primary/40 hover:bg-accent/20 focus-visible:ring-2 focus-visible:ring-ring sm:gap-4 sm:p-5"
    >
      <Avatar className="size-10">
        <AvatarFallback className="bg-muted font-bold text-foreground">
          {initials}
        </AvatarFallback>
      </Avatar>
      <div className="min-w-0 flex-1">
        <p className="truncate font-semibold text-foreground">{name}</p>
        {subtitle && (
          <p className="truncate text-xs text-muted-foreground">{subtitle}</p>
        )}
      </div>
      <span className="hidden rounded-md bg-muted p-2 text-muted-foreground sm:block">
        <Eye className="size-4" aria-hidden />
      </span>
      <UserStatusBadge status={status} />
    </Link>
  );
}
