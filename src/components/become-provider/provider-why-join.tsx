import { SectionHeading } from "@/components/shared/section-heading";
import { Check } from "lucide-react";
import { WHY_JOIN } from "./become-provider-data";

/** "Why Join Taskora?" with a photo and four reasons. */
export function ProviderWhyJoin() {
  return (
    <section className="bg-accent/60 px-4 py-11 sm:px-6 lg:px-12 lg:py-21">
      <div className="mx-auto grid max-w-320 items-center gap-8 md:grid-cols-[5fr_6fr] md:gap-14">
        <div className="relative aspect-11/10 overflow-hidden rounded-3xl shadow-xl shadow-foreground/10 md:aspect-6/5">
          <img
            src="/images/become-provider/why-join.webp"
            alt="Two tradespeople cutting timber with a mitre saw on a job"
            loading="lazy"
            className="size-full object-cover"
          />
          <span className="absolute bottom-5 left-5 flex h-12 items-center gap-2.5 rounded-full bg-card px-4.5 text-sm font-bold text-foreground shadow-xl">
            <span className="flex size-7 items-center justify-center rounded-full bg-success/15 text-success">
              <Check className="size-4" aria-hidden />
            </span>
            Task Completed!
          </span>
        </div>

        <div className="flex flex-col gap-7">
          <SectionHeading
            eyebrow="For Providers"
            title="Why Join "
            highlight="Taskora?"
            description="More than just tasks — a better way to grow your skills and income."
            className="items-center text-center md:items-start md:text-left"
          />
          <ul className="grid gap-5 sm:grid-cols-2 sm:gap-x-6 sm:gap-y-7">
            {WHY_JOIN.map(({ icon: Icon, title, description }) => (
              <li key={title} className="flex items-start gap-3.5">
                <span className="flex size-11.5 shrink-0 items-center justify-center rounded-[0.875rem] bg-primary text-primary-foreground">
                  <Icon className="size-5.5" aria-hidden />
                </span>
                <span className="flex flex-col gap-1">
                  <h3 className="font-bold text-foreground lg:text-lg">
                    {title}
                  </h3>
                  <p className="text-sm text-muted-foreground">{description}</p>
                </span>
              </li>
            ))}
          </ul>
        </div>
      </div>
    </section>
  );
}
