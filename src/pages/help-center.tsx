import { HelpIntroCard } from "@/components/help-center/help-intro-card";
import { HelpTopicGrid } from "@/components/help-center/help-topic-grid";
import { SupportDialog } from "@/components/help-center/support-dialog";
import { PageHeader } from "@/components/shared/page-header";
import { Button } from "@/components/ui/button";
import { Headset } from "lucide-react";

export default function HelpCenterPage() {
  return (
    <div className="px-4 py-6 sm:px-6 lg:px-12 lg:py-12">
      <div className="mx-auto flex max-w-300 flex-col">
        <PageHeader
          title="Help Center"
          subtitle="Find answers fast, manage your bookings, and get support when you need it."
        />

        <div className="mt-10 lg:mt-12">
          <HelpIntroCard />
        </div>

        <SupportDialog
          trigger={
            <Button className="mt-6 h-12 w-full px-8 text-base font-semibold sm:w-auto sm:self-start">
              <Headset data-icon="inline-start" />
              Get Support
            </Button>
          }
        />

        <div className="mt-10 lg:mt-12">
          <HelpTopicGrid />
        </div>
      </div>
    </div>
  );
}
