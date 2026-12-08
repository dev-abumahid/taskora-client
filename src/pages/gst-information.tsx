import { GST_SECTIONS } from "@/components/gst-information/gst-information-data";
import { PageHeader } from "@/components/shared/page-header";
import { PolicySection } from "@/components/shared/policy-section";

export default function GstInformationPage() {
  return (
    <div className="px-4 py-6 sm:px-6 lg:px-12 lg:py-12">
      <div className="mx-auto flex max-w-300 flex-col gap-12 pb-6 lg:pb-12">
        <PageHeader
          title="GST Information"
          subtitle="Understanding your GST obligations as a service provider or poster on the Taskora platform."
        />
        {GST_SECTIONS.map((section) => (
          <PolicySection key={section.title} {...section} />
        ))}
      </div>
    </div>
  );
}
