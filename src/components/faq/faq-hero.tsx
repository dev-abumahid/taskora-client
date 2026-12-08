export function FaqHero() {
  return (
    <section
      aria-labelledby="faq-hero-title"
      className="relative overflow-hidden bg-linear-to-r from-accent/30 to-accent/70 px-4 pt-10 sm:px-6 lg:px-12 lg:pt-0"
    >
      {/* Decorative background circle */}
      <div
        aria-hidden
        className="pointer-events-none absolute -right-16 -bottom-36 size-90 rounded-full bg-primary/10 lg:-right-22 lg:-bottom-64 lg:size-155"
      />

      <div className="relative mx-auto flex max-w-300 flex-col justify-between gap-6 lg:flex-row lg:items-end lg:gap-8">
        <div className="flex max-w-160 flex-col items-start gap-4 lg:py-14">
          <span className="inline-flex rounded-full bg-accent px-4.5 py-1.5 text-sm font-bold tracking-wider text-foreground uppercase">
            FAQ
          </span>

          <h1
            id="faq-hero-title"
            className="text-[2.5rem] leading-[1.06] font-bold tracking-tight text-foreground sm:text-5xl lg:text-[4.125rem]"
          >
            Frequently
            <br />
            Asked <span className="text-primary">Questions</span>
          </h1>

          <p className="max-w-xl text-base leading-relaxed font-medium text-foreground/85 sm:text-[1.0625rem]">
            Find quick answers to common questions about using Taskora.
          </p>
        </div>

        <div className="flex h-60 w-full shrink-0 items-end justify-center lg:h-90 lg:w-130 lg:justify-end">
          <img
            src="/images/faq/hero-woman-laptop.png"
            alt="Woman reading Taskora tips on her laptop"
            className="h-full w-auto object-contain object-bottom"
          />
        </div>
      </div>
    </section>
  );
}
