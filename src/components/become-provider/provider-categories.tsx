import { SectionHeading } from "@/components/shared/section-heading";
import { PROVIDER_CATEGORIES } from "./become-provider-data";

/** "Tasks You Can Offer Your Skills In": popular category tiles. */
export function ProviderCategories() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto grid max-w-320 items-center gap-6 rounded-[1.75rem] border border-primary/15 bg-accent/70 px-4 py-5.5 lg:grid-cols-[minmax(0,30rem)_1fr] lg:gap-12 lg:px-18 lg:py-7.5">
        <SectionHeading
          eyebrow="Popular Task Categories"
          title="Tasks You Can "
          highlight="Offer Your Skills In"
          description="From home services to everyday tasks, there are plenty of opportunities to showcase what you do best."
          className="items-center text-center lg:items-start lg:text-left"
        />
        <ul className="grid grid-cols-4 gap-2 sm:gap-3">
          {PROVIDER_CATEGORIES.map(({ icon: Icon, label }) => (
            <li
              key={label}
              className="flex flex-col items-center gap-2 rounded-xl bg-primary px-0.5 py-3 text-center font-heading text-xs font-semibold text-primary-foreground shadow-md shadow-primary/30 transition-transform hover:-translate-y-0.75 sm:gap-2.5 sm:px-1.5 sm:py-4 sm:text-sm"
            >
              <span className="flex size-8 items-center justify-center rounded-full bg-card text-primary sm:size-11">
                <Icon className="size-4 sm:size-5.5" aria-hidden />
              </span>
              {label} 
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
