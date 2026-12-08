import { FaqAccordion } from "@/components/faq/faq-accordion";
import { FaqExplore } from "@/components/faq/faq-explore";
import { FaqHero } from "@/components/faq/faq-hero";
import { AppPromoBanner } from "@/components/shared/app-promo-banner";
import { SectionContainer } from "@/components/shared/section-container";
import { useGetReferralProgramsQuery } from "@/redux/apis/program.api";

/** FAQ Page, ported from old_flutter faq_page.dart. */
export default function FaqPage() {
  const { data } = useGetReferralProgramsQuery();
  const providerReward = data?.data.programs.find(
    (program) => program.program === "provider",
  )?.referralReward;

  return (
    <>
      <FaqHero />
      <FaqAccordion />
      <FaqExplore referralReward={providerReward} />
      <SectionContainer className="pt-0 pb-10 lg:pb-16">
        <AppPromoBanner />
      </SectionContainer>
    </>
  );
}
