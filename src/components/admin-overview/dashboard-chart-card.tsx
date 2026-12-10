import { QueryState } from "@/components/shared/query-state";
import {
  Card,
  CardAction,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import type { ReactNode } from "react";
import { ChangeIndicator } from "./change-indicator";
import { YearSelect } from "./year-select";

type DashboardChartCardProps = {
  title: string;
  subtitle: string;
  year: number;
  onYearChange: (year: number) => void;
  /** Change against the previous year, when loaded. */
  changePercent?: number;
  isLoading: boolean;
  isError: boolean;
  isEmpty: boolean;
  onRetry: () => void;
  errorMessage: string;
  emptyMessage: string;
  children: ReactNode;
};

/** Card with a title, a year picker and the yearly change around a chart. */
export function DashboardChartCard({
  title,
  subtitle,
  year,
  onYearChange,
  changePercent,
  isLoading,
  isError,
  isEmpty,
  onRetry,
  errorMessage,
  emptyMessage,
  children,
}: DashboardChartCardProps) {
  return (
    <Card className="min-w-0">
      <CardHeader>
        <CardTitle className="text-lg font-semibold">{title}</CardTitle>
        <CardDescription>{subtitle}</CardDescription>
        <CardAction>
          <YearSelect
            value={year}
            onChange={onYearChange}
            label={`${title} year`}
          />
        </CardAction>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="flex min-h-5 justify-end">
          {changePercent !== undefined && !isLoading && !isError && (
            <ChangeIndicator percent={changePercent} />
          )}
        </div>
        <QueryState
          isLoading={isLoading}
          isError={isError}
          isEmpty={isEmpty}
          onRetry={onRetry}
          loading={<Skeleton className="h-64 rounded-lg" />}
          errorMessage={errorMessage}
          emptyMessage={emptyMessage}
          className="min-h-64"
        >
          {children}
        </QueryState>
      </CardContent>
    </Card>
  );
}
