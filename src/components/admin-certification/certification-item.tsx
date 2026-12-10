import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { formatDate } from "@/lib/format";
import { PATHS } from "@/routes/paths";
import type { T_certification, T_certification_status } from "@/types/admin";
import { Eye, User } from "lucide-react";
import { Link } from "react-router";

type CertificationItemProps = {
  certification: T_certification;
  /** The tab it is listed under; the list API returns no status. */
  status: T_certification_status;
};

/** Provider photo, name and date; opens the provider's certification details. */
export function CertificationItem({
  certification,
  status,
}: CertificationItemProps) {
  const name = certification.providerName?.trim() || "Unknown Provider";

  return (
    <Link
      to={PATHS.adminCertificationDetails(certification.providerId)}
      className="flex items-center gap-3 rounded-xl border bg-card p-4 shadow-xs transition-colors outline-none hover:border-primary/40 hover:bg-accent/20 focus-visible:ring-2 focus-visible:ring-ring sm:gap-4 sm:p-5"
    >
      <Avatar className="size-10">
        {certification.providerAvatarUrl && (
          <AvatarImage src={certification.providerAvatarUrl} alt="" />
        )}
        <AvatarFallback className="bg-muted text-muted-foreground">
          <User className="size-5" aria-hidden />
        </AvatarFallback>
      </Avatar>
      <div className="min-w-0 flex-1">
        <p className="truncate font-semibold text-foreground">{name}</p>
        {certification.submittedOn && (
          <p className="truncate text-xs text-muted-foreground">
            Submitted {formatDate(certification.submittedOn)}
          </p>
        )}
      </div>
      <span className="hidden rounded-md bg-muted p-2 text-muted-foreground sm:block">
        <Eye className="size-4" aria-hidden />
      </span>
      <UserStatusBadge status={status} />
    </Link>
  );
}
