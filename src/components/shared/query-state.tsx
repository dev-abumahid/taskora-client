import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { RotateCw } from "lucide-react";
import type { ReactNode } from "react";

type QueryStateProps = {
  isLoading: boolean;
  isError: boolean;
  isEmpty: boolean;
  onRetry: () => void;
  /** Placeholder shown while loading, usually a row of skeleton cards. */
  loading: ReactNode;
  errorMessage: string;
  emptyMessage: string;
  className?: string;
  children: ReactNode;
};

/** Renders loading, error, empty or the loaded content for an RTK Query result. */
export function QueryState({
  isLoading,
  isError,
  isEmpty,
  onRetry,
  loading,
  errorMessage,
  emptyMessage,
  className,
  children,
}: QueryStateProps) {
  if (isLoading) return <>{loading}</>;

  if (isError || isEmpty) {
    return (
      <div
        role={isError ? "alert" : "status"}
        className={cn(
          "flex min-h-48 flex-col items-center justify-center gap-3 text-center text-sm text-muted-foreground",
          className,
        )}
      >
        <p>{isError ? errorMessage : emptyMessage}</p>
        {isError && (
          <Button variant="outline" size="sm" onClick={onRetry}>
            <RotateCw data-icon="inline-start" />
            Retry
          </Button>
        )}
      </div>
    );
  }

  return <>{children}</>;
}
