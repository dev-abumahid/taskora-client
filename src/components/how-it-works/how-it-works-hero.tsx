import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowRight, Play } from "lucide-react";
import { Link } from "react-router";
import { HeroVisual } from "./hero-visual";

type HowItWorksHeroProps = {
  onSeeHowItWorks: () => void;
};

export function HowItWorksHero({ onSeeHowItWorks }: HowItWorksHeroProps) {
  return (
    <section
      aria-labelledby="how-it-works-title"
      className="bg-accent/40 px-4 py-10 sm:px-6 lg:px-12 lg:py-12"
    >
      <div className="mx-auto grid max-w-320 items-center gap-10 lg:grid-cols-[minmax(0,590px)_1fr]">
        <div className="flex flex-col items-start gap-4 lg:-mt-7 lg:gap-6">
          <p className="text-xs font-bold tracking-[0.17em] text-primary uppercase sm:text-sm">
            One Trusted Marketplace
          </p>
          <h1
            id="how-it-works-title"
            className="text-[2.5rem] leading-[1.1] font-bold tracking-tight text-foreground lg:text-[4.125rem] lg:leading-[1.06]"
          >
            Two Simple Paths. <br />
            <span className="text-primary">One Great Result.</span>
          </h1>
          <p className="max-w-xl text-[1.0625rem] leading-relaxed text-foreground/85">
            Whether you need help or provide it, Taskora makes every step
            simple, secure, and transparent.
          </p>
          <div className="mt-2 flex w-full flex-col gap-3 sm:w-auto sm:flex-row sm:gap-4">
            <Button
              asChild
              className="h-12 rounded-xl px-6 text-sm font-bold hover:shadow-lg hover:shadow-primary/20"
            >
              <Link to={PATHS.postTask}>
                Post a Task
                <ArrowRight data-icon="inline-end" className="size-5" />
              </Link>
            </Button>
            <Button
              variant="outline"
              onClick={onSeeHowItWorks}
              className="h-12 rounded-full border-primary px-6 text-sm font-bold text-primary hover:bg-primary/10 hover:text-primary dark:border-primary"
            >
              <Play data-icon="inline-start" className="size-5 fill-primary" />
              See How It Works
            </Button>
          </div>
        </div>

        <HeroVisual />
      </div>
    </section>
  );
}
