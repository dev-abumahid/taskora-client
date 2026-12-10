import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { cn } from "cn";
import { CheckCircle2, CircleAlert, Lock } from "lucide-react";
import type { ReactNode } from "react";

type SettingsCardProps = {
  title: string;
  description?: string;
  action?: ReactNode;
  children: ReactNode;
  className?: string;
};

/** Shared titled card for provider account settings sections. */
export function SettingsCard({
  title,
  description,
  action,
  children,
  className,
}: SettingsCardProps) {
  return (
    <Card className={cn("h-full", className)}>
      <CardHeader className="flex flex-row items-start justify-between gap-3 border-b pb-4">
        <div className="space-y-1">
          <CardTitle className="text-lg font-semibold text-foreground">
            {title}
          </CardTitle>
          {description && (
            <p className="text-xs text-muted-foreground">{description}</p>
          )}
        </div>
        {action}
      </CardHeader>
      <CardContent className="pt-5">{children}</CardContent>
    </Card>
  );
}

/** Inline feedback banner for form errors or success messages. */
export function SettingsAlert({
  type,
  message,
}: {
  type: "error" | "success";
  message: string;
}) {
  const isError = type === "error";
  return (
    <div
      role={isError ? "alert" : "status"}
      className={cn(
        "flex items-start gap-2 rounded-lg border px-3 py-2.5 text-xs font-medium",
        isError
          ? "border-destructive/40 bg-destructive/10 text-destructive"
          : "border-success/40 bg-success/10 text-success",
      )}
    >
      {isError ? (
        <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
      ) : (
        <CheckCircle2 className="mt-0.5 size-4 shrink-0" aria-hidden />
      )}
      <span>{message}</span>
    </div>
  );
}

/** Lock screen shown on protected tabs until the provider completes their profile. */
export function ProtectedTabGuard({
  isLocked,
  onGoToProfile,
  children,
}: {
  isLocked: boolean;
  onGoToProfile: () => void;
  children: ReactNode;
}) {
  if (!isLocked) return <>{children}</>;

  return (
    <div className="flex min-h-72 flex-col items-center justify-center gap-4 rounded-xl border bg-card p-8 text-center">
      <div className="rounded-full bg-muted p-4 text-muted-foreground">
        <Lock className="size-8" aria-hidden />
      </div>
      <div className="space-y-1">
        <h2 className="text-lg font-semibold text-foreground">
          Complete your profile first to proceed
        </h2>
        <p className="text-sm text-muted-foreground">
          Finish filling out your Profile Info to unlock this section.
        </p>
      </div>
      <Button type="button" onClick={onGoToProfile}>
        Go to Profile
      </Button>
    </div>
  );
}
