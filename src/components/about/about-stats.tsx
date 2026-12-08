import { cn } from "@/lib/utils";

const STATS = [
  { value: "AU", label: "Proudly Australian marketplace" },
  { value: "ABN", label: "Registered business · 14 696 072 189" },
  { value: "2026", label: "The year our story begins" },
  { value: "3", label: "Kinds of help: one-off, regular, specialist" },
];

/** Dark band of four facts, overlapping the bottom of the hero. */
export function AboutStats() {
  return (
    <div className="relative px-4 sm:px-6 lg:px-12">
      <dl className="mx-auto -mt-6 grid max-w-300 grid-cols-2 gap-y-3 rounded-[1.375rem] bg-linear-to-br from-brand-deep to-brand-deep-end px-1.5 py-3 shadow-xl shadow-brand-deep/25 md:-mt-8.5 md:grid-cols-4 md:px-3 md:py-4">
        {STATS.map(({ value, label }, index) => (
          <div
            key={value}
            className={cn(
              "flex flex-col-reverse items-center gap-1 border-brand-deep-foreground/25 px-3 py-2 text-center",
              index % 2 === 0 && "border-r",
              index < STATS.length - 1 && "md:border-r",
            )}
          >
            <dt className="text-xs leading-snug text-brand-deep-muted md:text-sm">
              {label}
            </dt>
            <dd className="text-2xl font-bold text-brand-deep-foreground md:text-3xl">
              {value}
            </dd>
          </div>
        ))}
      </dl>
    </div>
  );
}
