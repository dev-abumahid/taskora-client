import { cn } from "@/lib/utils";

/** Hand-drawn "smile" stroke drawn under a word, in the current text color. */
export function CurvedUnderline({ className }: { className?: string }) {
  return (
    <svg
      aria-hidden
      viewBox="0 0 100 8"
      preserveAspectRatio="none"
      className={cn("block h-2 w-full", className)}
    >
      <path
        d="M1 3 Q 50 9 99 1.6"
        fill="none"
        stroke="currentColor"
        strokeWidth="2.5"
        strokeLinecap="round"
        vectorEffect="non-scaling-stroke"
      />
    </svg>
  );
}
