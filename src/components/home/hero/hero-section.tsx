import { HeroSearchForm } from "./hero-search-form";
import { TrustBar } from "./trust-bar";

/** Landing hero: headline, category/location search and the trust bar. */
export function HeroSection() {
  return (
    <section aria-labelledby="hero-title">
      <div className="relative overflow-hidden bg-linear-to-br from-primary/8 via-background to-primary/15">
        <img
          src="/images/hero.png"
          alt=""
          aria-hidden
          className="absolute inset-0 hidden size-full object-cover object-right lg:block dark:opacity-40"
        />
        <div className="relative mx-auto flex max-w-300 px-4 py-14 sm:px-6 sm:py-20 lg:min-h-172 lg:items-center lg:px-12 lg:py-24 xl:px-0">
          <div className="flex w-full max-w-130 flex-col items-start gap-6">
            <p className="inline-flex items-center gap-2 rounded-full border border-primary/35 bg-card/65 py-1 pr-3.5 pl-1 shadow-[0_0_0_3px] shadow-primary/8 backdrop-blur-sm">
              <span className="rounded-full bg-primary px-3 py-1 text-[0.65rem] font-bold tracking-wider text-primary-foreground">
                TASKORA
              </span>
              <span className="text-xs font-medium text-foreground sm:text-sm">
                Making Everyday Tasks Easier
              </span>
            </p>

            <h1
              id="hero-title"
              className="text-[2.5rem] leading-[1.15] font-bold tracking-tight text-foreground lg:text-[4.125rem]"
            >
              Get Things <br className="hidden lg:block" />
              Done with <br />
              <span className="text-primary">Trusted Locals</span>
            </h1>

            <p className="max-w-md text-[0.95rem] leading-relaxed font-medium text-muted-foreground">
              Post any task, get competitive bids from verified providers, and
              hire with confidence. Australia's fastest-growing service
              marketplace.
            </p>

            <HeroSearchForm />
          </div>
        </div>
      </div>
      <TrustBar />
    </section>
  );
}
