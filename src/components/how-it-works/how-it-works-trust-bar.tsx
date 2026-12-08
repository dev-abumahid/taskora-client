import { TRUST_POINTS } from "./how-it-works-data";

/** Deep-blue strip with the four platform benefits. */
export function HowItWorksTrustBar() {
  return (
    <div className="bg-linear-to-br from-brand-deep to-brand-deep-end px-3.5 py-4 sm:px-6 lg:px-12">
      <ul className="mx-auto grid max-w-320 grid-cols-2 gap-x-2.5 gap-y-4 lg:grid-cols-4 lg:gap-0 lg:divide-x lg:divide-brand-deep-foreground/30">
        {TRUST_POINTS.map(({ icon: Icon, title, description }) => (
          <li key={title} className="flex items-center gap-2 lg:gap-4 lg:px-6">
            <span className="flex size-8.5 shrink-0 items-center justify-center rounded-full bg-card text-primary lg:size-14 lg:rounded-2xl lg:bg-brand-deep-foreground/15 lg:text-brand-deep-foreground">
              <Icon className="size-4.5 lg:size-6" aria-hidden />
            </span>
            <span className="flex min-w-0 flex-col gap-0.5">
              <span className="text-[0.8rem] font-semibold text-brand-deep-foreground lg:text-lg">
                {title}
              </span>
              <span className="text-[0.65rem] leading-snug text-brand-deep-muted lg:text-sm">
                {description}
              </span>
            </span>
          </li>
        ))}
      </ul>
    </div>
  );
}
