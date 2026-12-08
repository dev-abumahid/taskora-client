import { FaqList } from "@/components/shared/faq-list";
import { SectionHeading } from "@/components/shared/section-heading";
import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowRight, MessageCircle } from "lucide-react";
import { Link } from "react-router";
import { PROVIDER_FAQ } from "./become-provider-data";

function SupportCard() {
  return (
    <aside className="flex flex-col items-start gap-3 overflow-hidden rounded-3xl bg-linear-to-br from-brand-deep to-brand-deep-end px-5 pt-6.5 text-brand-deep-foreground shadow-xl shadow-brand-deep/20 lg:px-5.5 lg:pt-7.5">
      <h3 className="text-2xl font-bold">Have a Question?</h3>
      <p className="text-brand-deep-muted">
        Can't find what you're looking for? Our team is here to help.
      </p>
      <Button
        asChild
        className="mt-1 h-11 rounded-full bg-card px-4.5 font-semibold text-primary shadow-md hover:bg-card/90"
      >
        <Link to={PATHS.contactUs}>
          <MessageCircle data-icon="inline-start" />
          Contact Support
          <ArrowRight data-icon="inline-end" />
        </Link>
      </Button>
      <img
        src="/images/referral/seeker.webp"
        alt=""
        loading="lazy"
        className="mx-auto mt-3 h-56 w-auto object-contain object-bottom"
      />
    </aside>
  );
}

/** Provider FAQ with a support card beside it. */
export function ProviderFaq() {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto flex max-w-320 flex-col gap-7 lg:gap-10">
        <SectionHeading
          eyebrow="FAQ"
          title="Frequently "
          highlight="Asked Questions"
          description="Find quick answers to common questions about getting started, finding work, payments and more."
          align="center"
        />
        <div className="grid gap-6 lg:grid-cols-[1fr_20rem] lg:items-start lg:gap-8">
          <FaqList items={PROVIDER_FAQ} idPrefix="provider-faq" />
          <SupportCard />
        </div>
      </div>
    </section>
  );
}
