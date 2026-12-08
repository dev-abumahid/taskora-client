import { BlogSection } from "@/components/home/blog/blog-section";
import { CategoriesSection } from "@/components/home/categories/categories-section";
import { FreedomToChooseSection } from "@/components/home/freedom/freedom-to-choose-section";
import { HeroSection } from "@/components/home/hero/hero-section";
import { PostTaskSection } from "@/components/home/post-task/post-task-section";
import { RecentTasksSection } from "@/components/home/recent-tasks/recent-tasks-section";
import { ReviewsSection } from "@/components/home/reviews/reviews-section";

/** Public landing page, ported from old_flutter landing_page.dart. */
const HomePage = () => {
  return (
    <>
      <HeroSection />
      <PostTaskSection />
      <RecentTasksSection />
      <CategoriesSection />
      <ReviewsSection />
      <FreedomToChooseSection />
      <BlogSection />
    </>
  );
};

export default HomePage;
