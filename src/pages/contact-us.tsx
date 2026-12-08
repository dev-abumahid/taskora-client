import { ContactForm } from "@/components/contact-us/contact-form";
import { ContactInfoPanel } from "@/components/contact-us/contact-info-panel";
import { PageHeader } from "@/components/shared/page-header";
import { SectionContainer } from "@/components/shared/section-container";

/** Contact Us Page, ported from old_flutter contact_us_page.dart & contact_us_content.dart. */
export default function ContactUsPage() {
  return (
    <SectionContainer className="py-8 sm:py-10 lg:py-12">
      <PageHeader
        title="Contact Us"
        subtitle="Three simple steps to get your task done by a trusted local"
      />

      <div className="mt-8 rounded-3xl border border-border bg-card p-6 shadow-sm sm:p-8 lg:mt-10">
        <div className="flex flex-col gap-8 lg:flex-row lg:items-start lg:gap-10">
          <div className="order-2 lg:order-1">
            <ContactInfoPanel />
          </div>
          <div className="order-1 flex-1 lg:order-2">
            <ContactForm />
          </div>
        </div>
      </div>
    </SectionContainer>
  );
}
