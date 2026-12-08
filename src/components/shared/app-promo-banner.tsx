import { cn } from "@/lib/utils";
import { Apple, Play } from "lucide-react";

const STORE_BADGES = [
  { icon: Apple, smallText: "Download on the", boldText: "App Store" },
  { icon: Play, smallText: "Get it on", boldText: "Google Play" },
];

function PromoArtwork({ className }: { className?: string }) {
  return (
    <div aria-hidden className={cn("relative", className)}>
      <img
        src="/images/how-it-works/app-promo-1.webp"
        alt=""
        loading="lazy"
        className="absolute bottom-0 left-[4.5%] h-[92%] w-auto object-contain"
      />
      <img
        src="/images/how-it-works/app-promo-2.webp"
        alt=""
        loading="lazy"
        className="absolute bottom-0 left-[37%] h-full w-auto object-contain"
      />
    </div>
  );
}

/** "Get More Done with the Taskora App" banner. Store links are coming soon. */
export function AppPromoBanner() {
  return (
    <div className="relative md:pt-12">
      <div className="flex flex-col items-center gap-3 overflow-hidden rounded-[1.75rem] bg-linear-to-br from-brand-deep-end to-brand-deep pt-3 md:min-h-62.5 md:flex-row md:overflow-visible md:pt-0">
        <PromoArtwork className="h-50 w-80 shrink-0 md:absolute md:bottom-0 md:left-9 md:h-77.5 md:w-110" />

        <div className="flex flex-col items-center gap-4 px-5 pb-7 text-center md:ml-auto md:max-w-[calc(100%-29rem)] md:items-start md:px-12 md:py-9 md:text-left lg:max-w-[calc(100%-31rem)]">
          <h2 className="text-[1.625rem] leading-tight font-bold text-brand-deep-foreground lg:text-[2.625rem]">
            Get More Done with the Taskora App
          </h2>
          <p className="text-[0.95rem] text-brand-deep-muted lg:text-lg">
            Post tasks, manage offers, message providers and track progress —
            all in one place.
          </p>
          <ul className="flex flex-wrap justify-center gap-3 md:justify-start">
            {STORE_BADGES.map(({ icon: Icon, smallText, boldText }) => (
              <li
                key={boldText}
                title={`${boldText}: coming soon`}
                className="flex items-center gap-2 rounded-lg border border-background/20 bg-foreground px-3.5 py-2 text-background shadow-md lg:px-5 lg:py-2.25"
              >
                <Icon
                  className="size-5.5 fill-current lg:size-6.5"
                  aria-hidden
                />
                <span className="flex flex-col leading-none">
                  <span className="text-[0.55rem] uppercase lg:text-[0.6rem]">
                    {smallText}
                  </span>
                  <span className="text-base font-semibold lg:text-lg">
                    {boldText}
                  </span>
                </span>
                <span className="sr-only">(coming soon)</span>
              </li>
            ))}
          </ul>
        </div>
      </div>
    </div>
  );
}
