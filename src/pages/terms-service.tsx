import { PageHeader } from "@/components/shared/page-header";
import { PolicySection } from "@/components/shared/policy-section";
import { SectionContainer } from "@/components/shared/section-container";
import { TERMS_SECTIONS } from "@/components/terms-service/terms-service-data";

/** Terms of Service Page, ported from old_flutter terms_of_service_page.dart & terms_of_service_content.dart. */
export default function TermsOfServicePage() {
  return (
    <SectionContainer className="py-8 sm:py-10 lg:py-12">
      <div className="flex flex-col gap-8">
        <PageHeader
          title="Terms of Service"
          subtitle="Version 1.0 • Effective Date: 07/07/2026"
        />

        {TERMS_SECTIONS.map((section) => (
          <PolicySection key={section.title} {...section} />
        ))}

        <p className="pt-4 text-center text-sm font-bold tracking-widest text-muted-foreground uppercase">
          END OF TERMS AND CONDITIONS
        </p>
      </div>
    </SectionContainer>
  );
}
