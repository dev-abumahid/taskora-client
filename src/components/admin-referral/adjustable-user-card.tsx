import { CopyIdButton } from "@/components/admin-shared/copy-id-button";
import { Button } from "@/components/ui/button";
import type { T_adjustable_user } from "@/types/admin-referral";

const initials = (name: string) =>
  name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase())
    .join("") || "U";

type AdjustableUserCardProps = {
  user: T_adjustable_user;
  onChange?: () => void;
};

/** The chosen recipient, with a copyable ID and an optional Change button. */
export function AdjustableUserCard({
  user,
  onChange,
}: AdjustableUserCardProps) {
  return (
    <div className="flex items-center gap-3 rounded-lg border border-primary/30 bg-primary/5 p-3">
      <span
        className="flex size-10 shrink-0 items-center justify-center rounded-full bg-primary/15 text-sm font-bold text-primary"
        aria-hidden
      >
        {initials(user.name)}
      </span>
      <div className="min-w-0 flex-1">
        <p className="truncate font-semibold text-foreground">{user.name}</p>
        <p className="truncate text-xs text-muted-foreground">
          {user.subtitle}
        </p>
        <p className="flex items-center gap-1 text-xs text-muted-foreground">
          ID:
          <span className="truncate font-mono" title={user.id}>
            {user.id}
          </span>
          <CopyIdButton id={user.id} label="Copy user ID" />
        </p>
      </div>
      {onChange && (
        <Button type="button" variant="outline" size="sm" onClick={onChange}>
          Change
        </Button>
      )}
    </div>
  );
}
