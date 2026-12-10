import { JobStatusBadge } from "@/components/provider-jobs/job-status-badge";
import { Button } from "@/components/ui/button";
import {
  Tooltip,
  TooltipContent,
  TooltipTrigger,
} from "@/components/ui/tooltip";
import { formatCurrency, formatDate, formatSnakeCase } from "@/lib/format";
import type { T_service_detail } from "@/types/seeker";
import { MapPin, Pencil } from "lucide-react";
import { DeleteJobDialog } from "./delete-job-dialog";
import { EditServiceDialog } from "./edit-service-dialog";
import { durationLabel } from "./service-details-utils";

type ServiceSummaryProps = {
  service: T_service_detail;
  showStatus: boolean;
  canEdit: boolean;
  onDeleted: () => void;
};

/** Title (with edit / delete), location | budget | category and the schedule. */
export function ServiceSummary({
  service,
  showStatus,
  canEdit,
  onDeleted,
}: ServiceSummaryProps) {
  const status = service.status.toLowerCase();
  const scheduledDays = service.scheduledDays ?? [];

  return (
    <div className="flex flex-col gap-4">
      {showStatus && <JobStatusBadge status={service.status} />}

      <div className="flex flex-wrap items-center gap-2">
        <h2 className="min-w-0 flex-1 text-xl font-medium text-foreground">
          {service.title}
        </h2>
        {canEdit &&
          (status === "bidding" ? (
            <Tooltip>
              <TooltipTrigger asChild>
                {/* Disabled buttons get no pointer events; the span shows the tip. */}
                <span tabIndex={0} className="rounded-md">
                  <Button
                    type="button"
                    variant="ghost"
                    size="icon"
                    disabled
                    aria-label="Edit service (not available while bidding)"
                  >
                    <Pencil />
                  </Button>
                </span>
              </TooltipTrigger>
              <TooltipContent>
                Edit not available at bidding stage
              </TooltipContent>
            </Tooltip>
          ) : (
            <EditServiceDialog service={service} />
          ))}
        {status === "posted" && (
          <DeleteJobDialog
            jobId={service.id}
            onDeleted={onDeleted}
            className="hidden sm:inline-flex"
          />
        )}
      </div>

      <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
        <span className="flex items-center gap-1.5">
          <MapPin className="size-4 shrink-0" aria-hidden />
          {service.locationText || "N/A"}
        </span>
        <span aria-hidden className="h-4 w-px bg-border" />
        <span>
          {formatCurrency(
            service.totalBudget ?? service.budgetPrice,
            service.currency,
          )}
        </span>
        <span aria-hidden className="h-4 w-px bg-border" />
        <span className="font-medium text-primary">
          {service.category?.name || "General"}
        </span>
      </div>

      <p className="text-sm text-muted-foreground">
        Duration:{" "}
        <span className="font-semibold text-foreground">
          {durationLabel(service.serviceDuration)}
        </span>
        {service.startDate && <>, from {formatDate(service.startDate)}</>}
        {scheduledDays.length > 0 && (
          <> - {scheduledDays.map(formatSnakeCase).join(", ")}</>
        )}
      </p>
    </div>
  );
}
