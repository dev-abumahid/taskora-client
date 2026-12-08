import { AboutAudienceCards } from "@/components/about/about-audience-cards";
import { AboutCta } from "@/components/about/about-cta";
import { AboutHero } from "@/components/about/about-hero";
import { AboutMission } from "@/components/about/about-mission";
import { AboutStats } from "@/components/about/about-stats";
import { AboutWhatWeDo } from "@/components/about/about-what-we-do";
import { DirectorMessage } from "@/components/about/director-message";
import { ExploreLinks } from "@/components/about/explore-links";
import { WhyTaskora } from "@/components/about/why-taskora";

export default function AboutUsPage() {
  return (
    <>
      <AboutHero />
      <AboutStats />
      <AboutMission />
      <AboutWhatWeDo />
      <AboutAudienceCards />
      <DirectorMessage />
      <WhyTaskora />
      <ExploreLinks />
      <AboutCta />
    </>
  );
}
