/** Red unread count on a header icon; hidden at 0. */
export function HeaderIconBadge({ count }: { count: number }) {
  if (count <= 0) return null;
  return (
    <span className="absolute -top-2 -right-2.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-[0.625rem] leading-none font-semibold text-primary-foreground tabular-nums">
      {count > 99 ? "99+" : count}
    </span>
  );
}
