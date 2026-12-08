import { CategoryGrid } from "@/components/category/category-grid";
import { PageHeader } from "@/components/shared/page-header";

/** All service categories, ported from old_flutter category_list_page.dart. */
export default function CategoryPage() {
  return (
    <section className="px-4 py-8 sm:px-6 lg:px-12 lg:py-12">
      <div className="mx-auto flex max-w-300 flex-col gap-8">
        <PageHeader
          title="Categories"
          subtitle="Tasks posted by people near you"
        />
        <CategoryGrid />
      </div>
    </section>
  );
}
