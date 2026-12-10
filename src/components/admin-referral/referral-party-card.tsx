import { CopyIdButton } from "@/components/admin-shared/copy-id-button";
import type { T_referral_party } from "@/types/admin-referral";
import { MapPin, Phone } from "lucide-react";
import { RolePill } from "./role-pill";

type ReferralPartyCardProps = {
  title: string;
  party?: T_referral_party;
  role?: string;
};

/** Profile of the inviter or the new user in the referral details. */
export function ReferralPartyCard({
  title,
  party,
  role,
}: ReferralPartyCardProps) {
  return (
    <section className="min-w-0 space-y-3 rounded-xl border p-4">
      <div className="flex items-center justify-between gap-2">
        <h4 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
          {title}
        </h4>
        <RolePill role={party?.role || role || "User"} />
      </div>
      <div>
        <p className="font-semibold text-foreground">
          {party?.name ?? "Profile Not Created"}
        </p>
        <p className="truncate text-sm text-muted-foreground">
          {party?.email || "No email available"}
        </p>
      </div>
      <ul className="space-y-1.5 text-xs text-muted-foreground">
        {party?.referralCode && (
          <li>
            Ref Code:{" "}
            <span className="font-mono font-semibold text-foreground">
              {party.referralCode}
            </span>
          </li>
        )}
        {party?.phone && (
          <li className="flex items-center gap-1.5">
            <Phone className="size-3.5" aria-hidden />
            {party.phone}
          </li>
        )}
        {party?.location && (
          <li className="flex items-center gap-1.5">
            <MapPin className="size-3.5" aria-hidden />
            {party.location}
          </li>
        )}
        {party?.id && (
          <li className="flex items-center gap-1">
            ID:
            <span className="truncate font-mono" title={party.id}>
              {party.id}
            </span>
            <CopyIdButton id={party.id} label="Copy user ID" />
          </li>
        )}
      </ul>
    </section>
  );
}
