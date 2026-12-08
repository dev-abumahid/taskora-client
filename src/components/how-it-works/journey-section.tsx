import { SectionHeading } from "@/components/shared/section-heading";
import { useState } from "react";
import { AudienceToggle } from "./audience-toggle";
import { JOURNEY_STEPS, type Audience } from "./how-it-works-data";
import { JourneyActionBanner } from "./journey-action-banner";
import { JourneyTimeline } from "./journey-timeline";

const PANEL_ID = "journey-steps";

/** Heading, seeker/provider switch, call-to-action and the five steps. */
export function JourneySection(props: React.ComponentProps<"section">) {
  const [audience, setAudience] = useState<Audience>("seeker");

  return (
    <section
      className="scroll-mt-6 px-4 pt-10 sm:px-6 lg:px-12 lg:pt-16"
      {...props}
    >
      <div className="mx-auto flex max-w-320 flex-col gap-6 lg:gap-10">
        <div className="flex flex-col gap-6 lg:gap-7">
          <SectionHeading
            eyebrow="One Platform. Two Ways to Grow."
            title="Five Simple Steps. "
            highlight="Endless Possibilities."
            description="Find the right help or turn your skills into opportunities. With Taskora, getting started has never been easier."
            align="center"
          />
          <AudienceToggle
            value={audience}
            onChange={setAudience}
            controls={PANEL_ID}
          />
        </div>

        <div
          id={PANEL_ID}
          role="tabpanel"
          aria-labelledby={`audience-tab-${audience}`}
          key={audience}
          className="flex animate-in flex-col gap-6 duration-300 fade-in-0 slide-in-from-bottom-2 lg:gap-10"
        >
          <JourneyActionBanner audience={audience} />
          <JourneyTimeline steps={JOURNEY_STEPS[audience]} />
        </div>
      </div>
    </section>
  );
}
