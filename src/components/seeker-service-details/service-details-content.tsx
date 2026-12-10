import { PhotoGallery } from "@/components/shared/photo-gallery";
import { Separator } from "@/components/ui/separator";
import type { T_service_detail } from "@/types/seeker";
import { HiredProvider } from "./hired-provider";
import { ServiceActions } from "./service-actions";
import { isCancelled, stepOf } from "./service-details-utils";
import { ServiceStatusStepper } from "./service-status-stepper";
import { ServiceSummary } from "./service-summary";

type ServiceDetailsContentProps = {
  service: T_service_detail;
  /** After the service is deleted or cancelled. */
  onClosed: () => void;
};

/** Status rail, summary, provider, description, photos and actions. */
export function ServiceDetailsContent({
  service,
  onClosed,
}: ServiceDetailsContentProps) {
  const step = stepOf(service.status);
  const cancelled = isCancelled(service.status);
  const photos = service.photos
    .slice()
    .sort((a, b) => a.sortOrder - b.sortOrder)
    .map((photo) => photo.fileUrl)
    .filter(Boolean);

  return (
    <article className="flex flex-col gap-6 rounded-xl border bg-card p-4 shadow-sm sm:p-6">
      <ServiceStatusStepper steps={service.statusRail} />

      {step === 5 && <HiredProvider service={service} />}

      <ServiceSummary
        service={service}
        showStatus={step <= 3}
        canEdit={!cancelled && step <= 1}
        onDeleted={onClosed}
      />

      <Separator />
      <section className="flex flex-col gap-3">
        <h3 className="text-base font-medium text-foreground">
          Task Description
        </h3>
        <p className="text-base whitespace-pre-line text-muted-foreground">
          {service.description || "N/A"}
        </p>
      </section>

      {photos.length > 0 && (
        <>
          <Separator />
          <section className="flex flex-col gap-3">
            <h3 className="text-base font-medium text-foreground">Photos</h3>
            <PhotoGallery urls={photos} label={service.title} />
          </section>
        </>
      )}

      {!cancelled && (
        <>
          <Separator />
          <ServiceActions service={service} step={step} onClosed={onClosed} />
        </>
      )}
    </article>
  );
}
