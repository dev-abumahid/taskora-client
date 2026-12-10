import type { T_admin_category } from "@/types/admin-category";
import { CategoryImage } from "./category-image";

const MEDIA = [
  { key: "bannerUrl", label: "Banner" },
  { key: "cover", label: "Cover Image" },
  { key: "subCover", label: "SubCover Image" },
] as const;

/** Banner, cover and sub-cover images of a category, when set. */
export function CategoryMediaPreview({
  category,
}: {
  category: T_admin_category;
}) {
  const media = MEDIA.filter(({ key }) => category[key]);
  if (media.length === 0) return null;

  return (
    <section className="grid gap-4 sm:grid-cols-2">
      {media.map(({ key, label }) => (
        <figure key={key} className="space-y-2">
          <figcaption className="text-sm font-semibold text-foreground">
            {label}
          </figcaption>
          <CategoryImage
            url={category[key]}
            alt={`${category.name} ${label.toLowerCase()}`}
            className="aspect-video w-full rounded-lg border object-cover"
            iconClassName="size-6"
          />
        </figure>
      ))}
    </section>
  );
}
