import { FaqList } from "@/components/shared/faq-list";
import { SectionContainer } from "@/components/shared/section-container";
import { FAQ_ITEMS } from "./faq-data";

export function FaqAccordion() {
  return (
    <SectionContainer className="py-6 sm:py-8 lg:py-10">
      <FaqList items={FAQ_ITEMS} />
    </SectionContainer>
  );
}
