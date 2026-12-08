import { SectionHeading } from "@/components/shared/section-heading";
import {
  ShieldCheck,
  Sparkles,
  Users,
  Zap,
  type LucideIcon,
} from "lucide-react";

const REASONS: { icon: LucideIcon; title: string; description: string }[] = [
  {
    icon: ShieldCheck,
    title: "Safe & Reliable",
    description: "Verified users and secure payments",
  },
  {
    icon: Zap,
    title: "Flexible & Convenient",
    description: "Get help or find work on your schedule",
  },
  {
    icon: Users,
    title: "A Growing Community",
    description: "People helping people across different needs",
  },
  {
    icon: Sparkles,
    title: "Built for You",
    description: "Simple, transparent and easy to use",
  },
];

/** "A Better Task Experience": four reasons to use Taskora. */
export function WhyTaskora() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-300 flex-col gap-7 md:gap-10">
        <SectionHeading
          eyebrow="Why Taskora"
          title="A Better "
          highlight="Task Experience"
          align="center"
        />
        <ul className="grid grid-cols-2 gap-3 lg:grid-cols-4 lg:gap-5">
          {REASONS.map(({ icon: Icon, title, description }) => (
            <li
              key={title}
              className="flex flex-col items-center gap-3 rounded-[1.125rem] border bg-card px-3.5 py-4.5 text-center shadow-md shadow-foreground/5 md:rounded-[1.375rem] md:px-6 md:py-7"
            >
              <span className="flex size-11 items-center justify-center rounded-[0.875rem] bg-primary text-primary-foreground md:size-14 md:rounded-[1.125rem]">
                <Icon className="size-5 md:size-6" aria-hidden />
              </span>
              <h3 className="font-bold text-foreground md:text-lg">{title}</h3>
              <p className="text-xs text-muted-foreground md:text-sm">
                {description}
              </p>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
