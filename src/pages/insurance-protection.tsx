import {
  INSURANCE_EFFECTIVE_DATE,
  INSURANCE_SECTIONS,
} from "@/components/insurance-protection/insurance-policy-data";
import { PageHeader } from "@/components/shared/page-header";
import { PolicySection } from "@/components/shared/policy-section";

export default function InsuranceProtection() {
  return (
    <div className="px-4 py-6 sm:px-6 lg:px-12 lg:py-12">
      <article className="mx-auto flex max-w-300 flex-col gap-8 pb-6 lg:gap-10 lg:pb-12">
        <PageHeader
          title="Taskora Third-Party Insurance Policy"
          subtitle={`Effective Date: ${INSURANCE_EFFECTIVE_DATE}`}
        />
        {INSURANCE_SECTIONS.map((section) => (
          <PolicySection key={section.title} {...section} />
        ))}
        <p className="border-t pt-8 text-center text-sm font-semibold tracking-widest text-muted-foreground">
          END OF INSURANCE POLICY
        </p>
      </article>
    </div>
  );
}
