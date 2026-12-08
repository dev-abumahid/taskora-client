import { SectionHeading } from "@/components/shared/section-heading";
import { PROCESS_STEPS } from "./become-provider-data";

/** "A Simple Process to Start Earning": five numbered steps. */
export function ProviderProcess(props: React.ComponentProps<"section">) {
  return (
    <section
      className="scroll-mt-6 px-4 py-11 sm:px-6 lg:px-12 lg:py-21"
      {...props}
    >
      <div className="mx-auto flex max-w-320 flex-col gap-8 lg:gap-12">
        <SectionHeading
          eyebrow="Get Started"
          title="A Simple Process to "
          highlight="Start Earning"
          description="Get started in minutes and turn your skills into real income."
          align="center"
        />

        <ol className="grid gap-5 sm:grid-cols-2 lg:grid-cols-5 lg:gap-4">
          {PROCESS_STEPS.map(({ icon: Icon, title, description }, index) => (
            <li
              key={title}
              className="relative flex items-center gap-4 rounded-[1.125rem] border bg-card px-4 py-4.5 shadow-sm transition-all duration-200 lg:flex-col lg:gap-4 lg:rounded-[1.25rem] lg:px-4 lg:pt-9.5 lg:pb-6.5 lg:text-center lg:hover:-translate-y-0.75 lg:hover:border-primary/35 lg:hover:shadow-lg"
            >
              <span className="absolute -top-2.5 -left-2 flex size-7 items-center justify-center rounded-full border-3 border-card bg-foreground text-xs font-bold text-background shadow-md lg:-top-4 lg:left-1/2 lg:size-8.5 lg:-translate-x-1/2 lg:text-sm">
                {index + 1}
              </span>
              <span className="flex size-12.5 shrink-0 items-center justify-center rounded-[0.95rem] bg-primary text-primary-foreground lg:size-16 lg:rounded-[1.125rem]">
                <Icon className="size-6 lg:size-7" aria-hidden />
              </span>
              <span className="flex flex-col gap-1 lg:gap-2">
                <h3 className="font-bold text-foreground lg:text-lg lg:leading-snug">
                  {title}
                </h3>
                <p className="text-sm text-muted-foreground">{description}</p>
              </span>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
