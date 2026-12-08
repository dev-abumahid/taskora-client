import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { PATHS } from "@/routes/paths";
import {
  ArrowRight,
  CircleCheck,
  ShieldCheck,
  Users,
  Zap,
  type LucideIcon,
} from "lucide-react";
import { Link } from "react-router";
import { CurvedUnderline } from "./curved-underline";

const FEATURES: { icon: LucideIcon; label: string }[] = [
  { icon: Users, label: "Real People" },
  { icon: ShieldCheck, label: "Trusted & Secure" },
  { icon: Zap, label: "Everyday Tasks" },
];

function FloatingBadge({
  icon: Icon,
  label,
  iconClassName,
  className,
}: {
  icon: LucideIcon;
  label: string;
  iconClassName: string;
  className: string;
}) {
  return (
    <span
      className={cn(
        "absolute flex items-center gap-2.5 rounded-2xl bg-card py-2 pr-3 pl-2 text-xs font-bold text-foreground shadow-xl shadow-foreground/15 lg:py-2.5 lg:pr-4 lg:pl-2.5 lg:text-sm",
        className,
      )}
    >
      <span
        className={cn(
          "flex size-7 items-center justify-center rounded-full lg:size-8.5",
          iconClassName,
        )}
      >
        <Icon className="size-3.5 lg:size-4" aria-hidden />
      </span>
      {label}
    </span>
  );
}

/** "A Smarter Way to Get Things Done" with the people photo. */
export function AboutHero() {
  return (
    <section
      aria-labelledby="about-title"
      className="relative overflow-hidden bg-linear-to-r from-primary/5 to-primary/12 px-4 sm:px-6 lg:px-12"
    >
      <span
        aria-hidden
        className="absolute -top-40 -right-30 size-130 rounded-full bg-primary/7"
      />
      <span
        aria-hidden
        className="absolute -bottom-35 -left-22 size-85 rounded-full bg-primary/6"
      />

      <div className="relative mx-auto flex max-w-300 flex-col-reverse gap-6 pt-5 pb-14 md:grid md:grid-cols-[105fr_100fr] md:items-center md:gap-10 md:pt-14 md:pb-19">
        <div className="flex flex-col items-start gap-5">
          <p className="flex items-center gap-2.5 rounded-full bg-card py-1.75 pr-4 pl-2 shadow-md shadow-primary/10">
            <span className="rounded-full bg-primary px-2.5 py-1 text-xs font-bold tracking-wider text-primary-foreground">
              ABOUT
            </span>
            <span className="text-sm font-bold text-primary">Taskora</span>
          </p>

          <h1
            id="about-title"
            className="text-[2.375rem] leading-[1.1] font-bold tracking-tight text-foreground lg:text-[3.625rem]"
          >
            A Smarter Way to <br />
            Get Things{" "}
            <span className="inline-block text-primary">
              Done
              <CurvedUnderline className="-mt-1 lg:-mt-1.5" />
            </span>
          </h1>

          <p className="max-w-135 text-base leading-relaxed text-foreground/85 lg:text-lg">
            Taskora is a trusted task marketplace that connects people who need
            help with reliable, skilled providers — for everyday tasks, home
            jobs and more.
          </p>

          <div className="flex w-full flex-col gap-3 sm:w-auto sm:flex-row">
            <Button
              asChild
              className="h-12 rounded-xl px-6.5 text-[0.95rem] font-semibold shadow-lg shadow-primary/30"
            >
              <Link to={PATHS.postTask}>
                Post a Task
                <ArrowRight data-icon="inline-end" />
              </Link>
            </Button>
            <Button
              asChild
              variant="outline"
              className="h-12 rounded-xl border-primary px-6.5 text-[0.95rem] font-semibold text-primary hover:bg-primary/10 hover:text-primary dark:border-primary"
            >
              <Link to={PATHS.becomeProvider}>Become a Provider</Link>
            </Button>
          </div>

          <ul className="mt-2 grid w-full grid-cols-3 gap-2 sm:flex sm:w-auto sm:gap-6.5">
            {FEATURES.map(({ icon: Icon, label }) => (
              <li
                key={label}
                className="flex flex-col items-center gap-2 text-center text-xs font-semibold text-foreground sm:flex-row sm:text-left sm:text-sm"
              >
                <span className="flex size-12 shrink-0 items-center justify-center rounded-xl bg-card text-primary shadow-md shadow-foreground/10 sm:size-10.5">
                  <Icon className="size-4.5" aria-hidden />
                </span>
                {label}
              </li>
            ))}
          </ul>
        </div>

        <div className="relative h-80 md:h-115">
          <img
            src="/images/about/hero.webp"
            alt="A Taskora provider checking a task on their phone while a customer waits"
            className="size-full rounded-[1.25rem] object-contain md:rounded-[1.75rem] md:object-right"
          />
          <FloatingBadge
            icon={ShieldCheck}
            label="Secure payments"
            iconClassName="bg-accent text-primary"
            className="top-17.5 right-1.5 md:top-25 md:-right-2.5"
          />
          <FloatingBadge
            icon={CircleCheck}
            label="Tasks done right"
            iconClassName="bg-success/15 text-success"
            className="bottom-5 left-1.5 md:bottom-10 md:left-2.5"
          />
        </div>
      </div>
    </section>
  );
}
