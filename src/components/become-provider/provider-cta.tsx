import { Button } from "@/components/ui/button";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { PROVIDER_SIGNUP_URL } from "./become-provider-data";

/** "Ready to Start Earning on Taskora?" banner with the earnings app. */
export function ProviderCta() {
  return (
    <section className="px-4 py-11 sm:px-6 lg:px-12 lg:py-21">
      <div className="relative mx-auto flex max-w-300 flex-col overflow-hidden rounded-[1.75rem] bg-linear-to-br from-brand-deep to-brand-deep-end shadow-xl shadow-brand-deep/25 md:flex-row md:items-center">
        <div className="flex flex-col items-center gap-4 px-5.5 pt-7 text-center md:max-w-140 md:items-start md:py-11 md:pl-13 md:text-left">
          <h2 className="text-[1.75rem] leading-tight font-bold text-brand-deep-foreground lg:text-4xl">
            Ready to Start Earning on{" "}
            <span className="text-brand-highlight">Taskora?</span>
          </h2>
          <p className="text-brand-deep-muted lg:text-lg">
            Join as a provider today, set up your profile, and start finding
            work that fits your skills.
          </p>
          <Button
            asChild
            className="mt-1 h-12.5 rounded-full bg-card px-6.5 font-semibold text-primary shadow-lg shadow-foreground/20 transition-all hover:-translate-y-0.5 hover:bg-card/90"
          >
            <Link to={PROVIDER_SIGNUP_URL}>
              <ArrowRight data-icon="inline-start" />
              Become a Provider
            </Link>
          </Button>
        </div>
        <img
          src="/images/become-provider/earnings-phone.webp"
          alt=""
          loading="lazy"
          className="mx-auto mt-6 h-64 w-auto object-contain object-bottom md:absolute md:right-6 md:bottom-0 md:mt-0 md:h-[92%] lg:right-12"
        />
      </div>
    </section>
  );
}
