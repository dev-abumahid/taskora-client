import { BecomeProviderHero } from "@/components/become-provider/become-provider-hero";
import { ProviderCategories } from "@/components/become-provider/provider-categories";
import { ProviderCta } from "@/components/become-provider/provider-cta";
import { ProviderFaq } from "@/components/become-provider/provider-faq";
import { ProviderOffer } from "@/components/become-provider/provider-offer";
import { ProviderProcess } from "@/components/become-provider/provider-process";
import { ProviderTestimonials } from "@/components/become-provider/provider-testimonials";
import { ProviderWhyJoin } from "@/components/become-provider/provider-why-join";
import { buildReferralTerms } from "@/components/referral/referral-terms";
import { useGetReferralProgramsQuery } from "@/redux/apis/program.api";

const PROCESS_ID = "provider-process";

function scrollToProcess() {
  document
    .getElementById(PROCESS_ID)
    ?.scrollIntoView({ behavior: "smooth", block: "start" });
}

export default function BecomeProviderPage() {
  // Same request as the Flutter page: the provider program's minimum task
  // amount fills the sample price in the offer preview.
  const { data } = useGetReferralProgramsQuery();
  const { provider } = buildReferralTerms(data?.data.programs);

  return (
    <>
      <BecomeProviderHero onHowItWorks={scrollToProcess} />
      <ProviderProcess id={PROCESS_ID} />
      <ProviderWhyJoin />
      <ProviderOffer minimumPrice={provider.minimum} />
      <ProviderTestimonials />
      <ProviderCategories />
      <ProviderFaq />
      <ProviderCta />
    </>
  );
}
