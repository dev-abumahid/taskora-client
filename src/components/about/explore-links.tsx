import { SectionHeading } from "@/components/shared/section-heading";
import { PATHS } from "@/routes/paths";
import {
  ArrowRight,
  CircleHelp,
  Newspaper,
  Route,
  type LucideIcon,
} from "lucide-react";
import { Link } from "react-router";

const LINKS: {
  icon: LucideIcon;
  title: string;
  subtitle: string;
  to: string;
}[] = [
  {
    icon: Route,
    title: "How It Works",
    subtitle: "Five simple steps from post to done",
    to: PATHS.howItWorks,
  },
  {
    icon: CircleHelp,
    title: "FAQ",
    subtitle: "Answers to common questions",
    to: PATHS.faq,
  },
  {
    icon: Newspaper,
    title: "Blog",
    subtitle: "Tips, stories and more",
    to: PATHS.blog,
  },
];

/** "Learn More About Taskora": links to related pages. */
export function ExploreLinks() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-300 flex-col gap-7 md:gap-10">
        <SectionHeading
          eyebrow="Keep Exploring"
          title="Learn More "
          highlight="About Taskora"
          align="center"
        />
        <ul className="grid gap-3 md:grid-cols-3 md:gap-5">
          {LINKS.map(({ icon: Icon, title, subtitle, to }) => (
            <li key={title}>
              <Link
                to={to}
                className="group flex min-h-19 items-center gap-4 rounded-[1.25rem] bg-linear-to-br from-brand-deep to-brand-deep-end px-4.5 py-4 text-brand-deep-foreground shadow-lg shadow-brand-deep/20 transition-all duration-200 hover:-translate-y-0.5 hover:shadow-xl hover:shadow-brand-deep/35 focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none md:min-h-25 md:px-6.5 md:py-6"
              >
                <span className="flex size-12 shrink-0 items-center justify-center rounded-[0.875rem] bg-brand-deep-foreground/15">
                  <Icon className="size-6" aria-hidden />
                </span>
                <span className="flex flex-1 flex-col gap-0.5">
                  <span className="text-lg font-bold">{title}</span>
                  <span className="text-sm text-brand-deep-muted">
                    {subtitle}
                  </span>
                </span>
                <span className="flex size-8 shrink-0 items-center justify-center rounded-full bg-brand-deep-foreground/15 transition-colors group-hover:bg-brand-deep-foreground/30">
                  <ArrowRight className="size-4" aria-hidden />
                </span>
              </Link>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
