import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useMonthParam } from "@/hooks/use-month-param";
import { useTabParam } from "@/hooks/use-tab-param";
import type { ReactNode } from "react";
import { MonthFilter } from "./month-filter";

type ReviewTab<T extends string> = { value: T; label: string };

type ReviewTabsProps<T extends string> = {
  tabs: readonly ReviewTab<T>[];
  /** Content of one tab for the chosen month (`undefined` = all months). */
  renderTab: (status: T, month: number | undefined) => ReactNode;
};

/**
 * Status tabs plus a month filter, both kept in the URL (`?tab=&month=`).
 * The first tab opens by default.
 */
export function ReviewTabs<T extends string>({
  tabs,
  renderTab,
}: ReviewTabsProps<T>) {
  const [status, setStatus] = useTabParam(
    tabs.map((tab) => tab.value),
    tabs[0].value,
  );
  const [month, setMonth] = useMonthParam();

  return (
    <Tabs
      value={status}
      onValueChange={(next) => setStatus(next as T)}
      className="gap-6"
    >
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <TabsList className="grid h-auto w-full auto-cols-fr grid-flow-col rounded-xl bg-accent p-1 sm:flex sm:w-fit">
          {tabs.map((tab) => (
            <TabsTrigger
              key={tab.value}
              value={tab.value}
              className="h-9 rounded-lg px-5 text-sm font-medium data-[state=active]:font-semibold"
            >
              {tab.label}
            </TabsTrigger>
          ))}
        </TabsList>
        <MonthFilter value={month} onChange={setMonth} />
      </div>

      {tabs.map((tab) => (
        <TabsContent key={tab.value} value={tab.value}>
          {renderTab(tab.value, month)}
        </TabsContent>
      ))}
    </Tabs>
  );
}
