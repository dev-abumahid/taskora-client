import { cn } from "cn";

type UnreadBadgeProps = {
  count: number;
  className?: string;
};

export function UnreadBadge({ count, className }: UnreadBadgeProps) {
  if (count <= 0) return null;
  return (
    <span
      className={cn(
        "inline-flex min-w-5 shrink-0 items-center justify-center rounded-full bg-primary px-1.5 py-0.5 text-[0.7rem] font-semibold text-primary-foreground tabular-nums",
        className,
      )}
    >
      <span className="sr-only">Unread: </span>
      {count > 99 ? "99+" : count}
    </span>
  );
}
