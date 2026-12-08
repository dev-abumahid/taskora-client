import { SectionHeading } from "@/components/shared/section-heading";
import { PhoneMockup } from "./phone-mockup";

const STEPS = [
  {
    title: "Post a Task",
    description: "Describe what you need in clear details.",
  },
  {
    title: "Find a Provider",
    description: "Compare bids and choose the right match.",
  },
  {
    title: "Get It Done",
    description: "Your provider completes the task as agreed.",
  },
];

/** "Bringing People and Skills Together" with the three steps and the app. */
export function AboutWhatWeDo() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto grid max-w-300 gap-9 rounded-3xl bg-accent/60 px-4.5 py-6.5 md:grid-cols-[11fr_10fr] md:items-center md:gap-16 md:rounded-4xl md:px-16 md:py-14">
        <div className="flex flex-col gap-5 md:gap-7">
          <SectionHeading
            eyebrow="What We Do"
            title="Bringing People "
            highlight="and Skills Together"
            description="Whether it's a one-off task, regular help or a specialist job, Taskora makes it easy to post a task, find the right provider, and get it done."
          />
          <ol className="flex flex-col gap-3">
            {STEPS.map(({ title, description }, index) => (
              <li
                key={title}
                className="flex items-center gap-4.5 rounded-2xl border bg-card px-3.5 py-3 shadow-sm md:px-5 md:py-4"
              >
                <span className="flex size-10.5 shrink-0 items-center justify-center rounded-full bg-primary text-lg font-bold text-primary-foreground">
                  {index + 1}
                </span>
                <span className="flex flex-col gap-0.5">
                  <span className="font-bold text-foreground md:text-[1.0625rem]">
                    {title}
                  </span>
                  <span className="text-sm text-muted-foreground">
                    {description}
                  </span>
                </span>
              </li>
            ))}
          </ol>
        </div>
        <PhoneMockup />
      </div>
    </section>
  );
}
