import { PhotoGallery } from "@/components/shared/photo-gallery";
import { Separator } from "@/components/ui/separator";
import { formatCurrency, formatSnakeCase, formatTimeAgo } from "@/lib/format";
import type { T_job_detail } from "@/types/provider";
import { CalendarDays, Clock, MapPin } from "lucide-react";
import type { ReactNode } from "react";

type JobDetailSectionProps = {
  job: T_job_detail;
};

function Meta({ icon, children }: { icon: ReactNode; children: ReactNode }) {
  return (
    <span className="flex items-center gap-1 [&_svg]:size-3.5 [&_svg]:shrink-0">
      {icon}
      {children}
    </span>
  );
}

function SectionTitle({ children }: { children: ReactNode }) {
  return (
    <h2 className="text-base font-semibold text-foreground">{children}</h2>
  );
}

/** Category, title, meta, description, photos, budget and poster of a job. */
export function JobDetailSection({ job }: JobDetailSectionProps) {
  const duration = formatSnakeCase(job.serviceDuration);
  const photos = (job.photos ?? [])
    .slice()
    .sort((a, b) => (a.sortOrder ?? 0) - (b.sortOrder ?? 0))
    .map((photo) => photo.fileUrl)
    .filter(Boolean);

  return (
    <section className="flex min-w-0 flex-col gap-5">
      <span className="w-fit rounded-md bg-brand-orange/15 px-2 py-1 text-xs font-semibold text-brand-orange">
        {job.category?.name || "N/A"}
      </span>
      <h1 className="text-xl font-bold text-foreground">{job.title}</h1>
      <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-muted-foreground">
        {job.locationText && (
          <Meta icon={<MapPin aria-hidden />}>{job.locationText}</Meta>
        )}
        {job.createdAt && (
          <Meta icon={<Clock aria-hidden />}>
            <time dateTime={job.createdAt}>{formatTimeAgo(job.createdAt)}</time>
          </Meta>
        )}
        {duration && (
          <Meta icon={<CalendarDays aria-hidden />}>{duration}</Meta>
        )}
      </div>

      <Separator />
      <SectionTitle>Task Description</SectionTitle>
      <p className="text-sm leading-relaxed whitespace-pre-line text-muted-foreground">
        {job.description || "N/A"}
      </p>

      {photos.length > 0 && (
        <>
          <Separator />
          <SectionTitle>Photos</SectionTitle>
          <PhotoGallery urls={photos} label={job.title} />
        </>
      )}

      <Separator />
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <p className="text-xl font-bold text-primary">
            {formatCurrency(job.budgetPrice ?? 0, job.currency)}
          </p>
          <p className="text-xs text-muted-foreground">Budget</p>
        </div>
        {job.postedBy && (
          <div className="text-right">
            <p className="text-xs text-muted-foreground">Posted by</p>
            <p className="text-sm font-semibold text-foreground">
              {job.postedBy}
            </p>
          </div>
        )}
      </div>
    </section>
  );
}
