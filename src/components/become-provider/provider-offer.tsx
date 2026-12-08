import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowRight, CircleCheck } from "lucide-react";
import { Link } from "react-router";
import { OFFER_CHECKLIST } from "./become-provider-data";

function PreviewField({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex flex-col gap-1.5">
      <span className="text-xs font-semibold text-muted-foreground">
        {label}
      </span>
      <span className="rounded-lg border bg-card px-3 py-2.5 text-sm text-muted-foreground/80">
        {value}
      </span>
    </div>
  );
}

/** Static preview of the bid form a provider fills in (not interactive). */
function OfferFormPreview({ minimumPrice }: { minimumPrice: string }) {
  return (
    <div
      aria-hidden
      className="flex flex-col gap-3.5 rounded-2xl bg-card p-5 shadow-xl shadow-foreground/10"
    >
      <p className="font-heading text-lg font-bold text-foreground">
        Make an Offer
      </p>
      <div className="grid grid-cols-2 gap-3">
        <PreviewField label="Your Price (AUD)" value={minimumPrice} />
        <PreviewField label="Estimated Time" value="Within 2 days" />
      </div>
      <PreviewField
        label="Message (Optional)"
        value="I can complete this on your preferred date."
      />
      <span className="rounded-lg bg-primary py-2.5 text-center font-heading text-sm font-semibold text-primary-foreground">
        Submit Offer
      </span>
    </div>
  );
}

/** "Set Your Price & Work Your Way" with a bid form preview. */
export function ProviderOffer({ minimumPrice }: { minimumPrice: string }) {
  return (
    <section className="px-4 pt-11 sm:px-6 lg:px-12 lg:pt-21">
      <div className="mx-auto grid max-w-320 items-center gap-7 rounded-[1.75rem] border border-primary/20 bg-linear-to-br from-primary/8 to-primary/14 p-5.5 lg:grid-cols-[4fr_4fr_3fr] lg:gap-10 lg:p-11">
        <div className="flex flex-col items-center gap-4 text-center lg:items-start lg:text-left">
          <h2 className="text-3xl leading-tight font-bold text-foreground lg:text-4xl">
            Set Your Price &amp; <br />
            <span className="text-primary">Work Your Way</span>
          </h2>
          <p className="leading-relaxed text-foreground/80">
            Found a task that fits your skills? Set your price, share your
            availability, and make an offer. You can also discuss details with
            the task poster before starting.
          </p>
          <Button
            asChild
            className="mt-1 h-12 rounded-full px-6.5 font-semibold transition-all hover:-translate-y-0.5 hover:shadow-lg hover:shadow-primary/30"
          >
            <Link to={PATHS.browseServices}>
              <ArrowRight data-icon="inline-start" />
              Browse Tasks
            </Link>
          </Button>
        </div>

        <OfferFormPreview minimumPrice={minimumPrice} />

        <ul className="flex flex-col gap-3 lg:gap-4">
          {OFFER_CHECKLIST.map((item) => (
            <li
              key={item}
              className="flex items-center gap-3 font-semibold text-foreground"
            >
              <CircleCheck
                className="size-6.5 shrink-0 text-primary"
                aria-hidden
              />
              {item}
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
