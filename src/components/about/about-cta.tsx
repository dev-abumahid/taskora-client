import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { CurvedUnderline } from "./curved-underline";

function Tagline() {
  return (
    <p
      aria-hidden
      className="absolute right-4.5 bottom-4 -rotate-6 text-lg leading-snug font-bold text-brand-deep-foreground italic drop-shadow-[0_2px_8px_var(--color-brand-deep)] md:top-5.5 md:right-8.5 md:bottom-auto md:text-2xl"
    >
      More skills.
      <br />
      More opportunities.
      <br />
      Together.
      <CurvedUnderline className="mt-1 w-27.5 md:w-35" />
    </p>
  );
}

/** "Be Part of the Taskora Community" closing banner. */
export function AboutCta() {
  return (
    <section className="px-4 pt-11 pb-9 sm:px-6 lg:px-12 lg:pt-21 lg:pb-18">
      <div className="relative mx-auto flex max-w-300 flex-col overflow-hidden rounded-3xl bg-linear-to-br from-brand-deep to-brand-deep-end shadow-xl shadow-brand-deep/25 md:min-h-42 md:rounded-[1.75rem]">
        <div className="relative z-10 flex max-w-150 flex-col items-start gap-3 px-5 pt-6.5 pb-4.5 md:py-9 md:pr-0 md:max-w-[52%] md:pl-14">
          <h2 className="text-[1.75rem] leading-tight font-bold text-brand-deep-foreground md:text-[2rem]">
            Be Part of the <br className="md:hidden" />
            <span className="text-brand-highlight">Taskora Community</span>
          </h2>
          <p className="text-brand-deep-muted md:text-[1.0625rem]">
            Post a task, find the right help, or offer your own skills today —
            and experience a simpler way to get things done.
          </p>
          <Button
            asChild
            className="mt-2 h-11 rounded-full bg-card px-6 font-bold text-brand-deep-end shadow-lg shadow-foreground/15 transition-all hover:-translate-y-0.5 hover:bg-card/90 md:px-7"
          >
            <Link to={PATHS.howItWorks}>
              Join Taskora Today
              <ArrowRight data-icon="inline-end" />
            </Link>
          </Button>
        </div>

        <div className="relative h-52 md:absolute md:inset-y-0 md:right-0 md:h-auto md:w-[46%]">
          <img
            src="/images/about/cta.webp"
            alt=""
            loading="lazy"
            className="size-full object-cover mask-t-from-60% mask-t-to-100% md:mask-t-from-100% md:mask-l-from-58% md:mask-l-to-100%"
          />
          <Tagline />
        </div>
      </div>
    </section>
  );
}
