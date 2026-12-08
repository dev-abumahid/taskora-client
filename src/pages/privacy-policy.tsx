import { PRIVACY_POLICY_SECTIONS } from "@/components/privacy-policy/privacy-policy-data";
import { PageHeader } from "@/components/shared/page-header";
import { PolicySection } from "@/components/shared/policy-section";
import { SectionContainer } from "@/components/shared/section-container";

/** Privacy Policy Page, ported from old_flutter privacy_policy_page.dart & privacy_policy_content.dart. */
export default function PrivacyPolicyPage() {
  return (
    <SectionContainer className="py-8 sm:py-10 lg:py-12">
      <div className="flex flex-col gap-8">
        <PageHeader
          title="Privacy Policy"
          subtitle="Version 1.1 • Last Updated: 30/11/2026"
        />

        {PRIVACY_POLICY_SECTIONS.map((section) => (
          <PolicySection key={section.title} {...section} />
        ))}

        <p className="pt-4 text-center text-sm font-bold tracking-widest text-muted-foreground uppercase">
          END OF PRIVACY POLICY
        </p>
      </div>
    </SectionContainer>
  );
}
