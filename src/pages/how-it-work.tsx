import { HowItWorksHero } from "@/components/how-it-works/how-it-works-hero";
import { HowItWorksTrustBar } from "@/components/how-it-works/how-it-works-trust-bar";
import { JourneySection } from "@/components/how-it-works/journey-section";
import { AppPromoBanner } from "@/components/shared/app-promo-banner";
import { useEffect } from "react";
import { useSearchParams } from "react-router";

const JOURNEY_ID = "journey";

function scrollToJourney() {
  document
    .getElementById(JOURNEY_ID)
    ?.scrollIntoView({ behavior: "smooth", block: "start" });
}

/** How it Works, ported from old_flutter how_it_works_page.dart. */
export default function HowItWorkPage() {
  const [searchParams] = useSearchParams();
  const openAtJourney = searchParams.get("section") === JOURNEY_ID;

  // Links like /how-it-works?section=journey jump straight to the steps.
  useEffect(() => {
    if (openAtJourney) scrollToJourney();
  }, [openAtJourney]);

  return (
    <>
      <HowItWorksHero onSeeHowItWorks={scrollToJourney} />
      <HowItWorksTrustBar />
      <JourneySection id={JOURNEY_ID} />
      <div className="px-4 py-16 sm:px-6 lg:px-12">
        <div className="mx-auto max-w-7xl">
          <AppPromoBanner />
        </div>
      </div>
    </>
  );
}
