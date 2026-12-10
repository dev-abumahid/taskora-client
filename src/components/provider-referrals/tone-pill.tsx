import { cn } from "cn";
import { TONES, type T_tone } from "./wallet-format";

/** Small rounded status label. */
export function TonePill({ tone, label }: { tone: T_tone; label: string }) {
  return (
    <span
      className={cn(
        "inline-flex rounded-full px-2.5 py-0.5 text-xs font-semibold whitespace-nowrap capitalize",
        TONES[tone],
      )}
    >
      {label}
    </span>
  );
}
