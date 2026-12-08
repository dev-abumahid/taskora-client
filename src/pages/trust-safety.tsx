import { PageHeader } from "@/components/shared/page-header";
import { PolicySection } from "@/components/shared/policy-section";
import { SafetyPillars } from "@/components/trust-safety/safety-pillars";
import {
  SAFETY_INTRO,
  SAFETY_SECTIONS,
} from "@/components/trust-safety/trust-safety-data";

export default function TrustSafetyPage() {
  return (
    <div className="px-4 py-6 sm:px-6 lg:px-12 lg:py-12">
      <div className="mx-auto flex max-w-300 flex-col gap-12 pb-6 lg:pb-12">
        <div className="flex flex-col gap-10 lg:gap-12">
          <PageHeader
            title="Trust & Safety"
            subtitle="Simple steps to get your task done by a trusted local"
          />
          <PolicySection {...SAFETY_INTRO} />
        </div>

        <SafetyPillars />

        {SAFETY_SECTIONS.map((section) => (
          <PolicySection key={section.title} {...section} />
        ))}
      </div>
    </div>
  );
}
