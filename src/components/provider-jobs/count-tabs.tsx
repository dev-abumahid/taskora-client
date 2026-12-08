import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { cn } from "cn";
import type { ReactNode } from "react";

export type CountTab<T extends string> = {
  value: T;
  label: string;
};

type CountTabsProps<T extends string> = {
  tabs: CountTab<T>[];
  value: T;
  onValueChange: (value: T) => void;
  counts?: Partial<Record<T, number>>;
  /** Shown beside the tabs from `lg` (stacked below that). */
  toolbar?: ReactNode;
  /** Content of one tab; only the open tab is rendered. */
  renderTab: (value: T) => ReactNode;
  /** Classes for the tab list, e.g. a phone grid for four tabs. */
  listClassName?: string;
};

/** Tabs with a count bubble each, plus an optional toolbar on the same row. */
export function CountTabs<T extends string>({
  tabs,
  value,
  onValueChange,
  counts,
  toolbar,
  renderTab,
  listClassName,
}: CountTabsProps<T>) {
  return (
    <Tabs
      value={value}
      onValueChange={(next) => onValueChange(next as T)}
      className="gap-6"
    >
      <div className="flex flex-col gap-4 lg:flex-row lg:items-center">
        <TabsList
          className={cn(
            "h-auto w-full shrink-0 gap-1 rounded-xl bg-accent p-1 sm:w-fit",
            listClassName,
          )}
        >
          {tabs.map((tab) => (
            <TabsTrigger
              key={tab.value}
              value={tab.value}
              className="h-10 gap-1.5 rounded-lg px-1.5 text-sm font-medium data-[state=active]:font-semibold sm:flex-none sm:gap-3 sm:px-5 sm:text-base"
            >
              {tab.label}
              <span className="rounded-full bg-primary px-2 py-0.5 text-xs font-medium text-primary-foreground tabular-nums sm:px-3 sm:text-sm">
                {counts?.[tab.value] ?? 0}
              </span>
            </TabsTrigger>
          ))}
        </TabsList>
        {toolbar && <div className="min-w-0 flex-1">{toolbar}</div>}
      </div>

      {tabs.map((tab) => (
        <TabsContent key={tab.value} value={tab.value}>
          {renderTab(tab.value)}
        </TabsContent>
      ))}
    </Tabs>
  );
}
