import { SectionHeading } from "@/components/shared/section-heading";
import { Clock, ShieldCheck, Sparkles, type LucideIcon } from "lucide-react";

const VALUES: { icon: LucideIcon; title: string; description: string }[] = [
  {
    icon: Sparkles,
    title: "Simple",
    description: "Easy to post, bid and hire.",
  },
  {
    icon: ShieldCheck,
    title: "Safe",
    description: "Verified users and secure payments.",
  },
  {
    icon: Clock,
    title: "Flexible",
    description: "Get help or find work on your schedule.",
  },
];

/** "Make Everyday Tasks Easier" with the three values. */
export function AboutMission() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto grid max-w-300 gap-7 md:grid-cols-[42fr_58fr] md:items-center md:gap-12">
        <SectionHeading
          eyebrow="Our Mission"
          title="Make Everyday "
          highlight="Tasks Easier"
          description="To create a simple, safe and flexible platform where people can find the right help, get tasks done, and earn opportunities in their own time."
        />

        <ul className="grid gap-3 sm:grid-cols-3 sm:gap-4">
          {VALUES.map(({ icon: Icon, title, description }) => (
            <li
              key={title}
              className="flex items-center gap-4 rounded-2xl border bg-accent/60 p-4 sm:flex-col sm:gap-3 sm:px-4 sm:py-6 sm:text-center"
            >
              <span className="flex size-11 shrink-0 items-center justify-center rounded-xl bg-primary text-primary-foreground sm:size-13">
                <Icon className="size-5 sm:size-5.5" aria-hidden />
              </span>
              <span className="flex flex-col gap-0.5">
                <span className="text-lg font-bold text-foreground">
                  {title}
                </span>
                <span className="text-sm text-muted-foreground">
                  {description}
                </span>
              </span>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
