import { ReferralCta } from "@/components/referral/referral-cta";
import { ReferralExamples } from "@/components/referral/referral-examples";
import { ReferralHero } from "@/components/referral/referral-hero";
import { ReferralJourney } from "@/components/referral/referral-journey";
import { ReferralRewards } from "@/components/referral/referral-rewards";
import { ReferralSummary } from "@/components/referral/referral-summary";
import { buildReferralTerms } from "@/components/referral/referral-terms";
import { useGetReferralProgramsQuery } from "@/redux/apis/program.api";

const JOURNEY_ID = "referral-journey";

function scrollToJourney() {
  document
    .getElementById(JOURNEY_ID)
    ?.scrollIntoView({ behavior: "smooth", block: "start" });
}

export default function ReferralPage() {
  // Until the programs load (or if the request fails), the page shows the
  // default reward values, as the Flutter app did.
  const { data } = useGetReferralProgramsQuery();
  const terms = buildReferralTerms(data?.data.programs);

  return (
    <>
      <ReferralHero terms={terms} onHowItWorks={scrollToJourney} />
      <ReferralJourney id={JOURNEY_ID} terms={terms} />
      <ReferralRewards terms={terms} />
      <ReferralExamples terms={terms} />
      <ReferralSummary terms={terms} />
      <ReferralCta terms={terms} />
    </>
  );
}
