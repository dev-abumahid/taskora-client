import { cn } from "@/lib/utils";

/** Small uppercase role / program tag, e.g. PROVIDER / SEEKER PROGRAM. */
export function RolePill({
  role,
  className,
}: {
  role: string;
  className?: string;
}) {
  return (
    <span
      className={cn(
        "inline-flex rounded px-1.5 py-px text-[0.625rem] font-bold tracking-wide uppercase",
        role.toLowerCase().startsWith("provider")
          ? "bg-primary/10 text-primary"
          : "bg-brand-orange/15 text-brand-orange",
        className,
      )}
    >
      {role || "N/A"}
    </span>
  );
}
