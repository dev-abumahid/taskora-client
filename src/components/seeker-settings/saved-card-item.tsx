import { Button } from "@/components/ui/button";
import type { T_saved_card } from "@/types/seeker";
import { cn } from "cn";
import { CreditCard, LoaderCircle, Trash2 } from "lucide-react";

type SavedCardItemProps = {
  card: T_saved_card;
  isDeleting: boolean;
  isSettingDefault: boolean;
  onSetDefault: () => void;
  onDelete: () => void;
};

/** A saved card; pick it to make it the default, or remove it. */
export function SavedCardItem({
  card,
  isDeleting,
  isSettingDefault,
  onSetDefault,
  onDelete,
}: SavedCardItemProps) {
  const label = `${card.brand} •••• ${card.last4}`;

  return (
    <li
      className={cn(
        "flex items-center gap-3 rounded-lg border p-3 sm:p-4",
        card.isDefault && "border-primary bg-accent/40",
      )}
    >
      <span
        aria-hidden
        className="flex shrink-0 items-center justify-center rounded-md border bg-accent p-2 text-primary"
      >
        <CreditCard className="size-5" />
      </span>
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-semibold text-foreground capitalize">
          {label}
        </p>
        <p className="text-xs text-muted-foreground">Expires {card.expires}</p>
      </div>
      {card.isDefault ? (
        <span className="shrink-0 text-xs font-semibold text-primary">
          Default
        </span>
      ) : (
        <Button
          type="button"
          variant="ghost"
          size="sm"
          className="shrink-0 text-primary"
          disabled={isSettingDefault}
          onClick={onSetDefault}
        >
          {isSettingDefault ? "Saving..." : "Set default"}
        </Button>
      )}
      <Button
        type="button"
        variant="outline"
        size="icon"
        className="shrink-0 border-destructive/50 text-destructive hover:bg-destructive/10 hover:text-destructive"
        aria-label={`Remove ${label}`}
        disabled={isDeleting}
        onClick={onDelete}
      >
        {isDeleting ? (
          <LoaderCircle className="animate-spin" aria-hidden />
        ) : (
          <Trash2 aria-hidden />
        )}
      </Button>
    </li>
  );
}
