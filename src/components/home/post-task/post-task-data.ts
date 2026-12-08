import type { T_global_category } from "@/types/category";

export type PostTaskService = {
  /** Category id; empty for the built-in fallback cards (not clickable). */
  id: string;
  title: string;
  description: string;
  imageUrl: string;
};

/** Shown when the API returns no categories (same as the Flutter app). */
export const FALLBACK_SERVICES: PostTaskService[] = [
  {
    id: "",
    title: "Home Repairs",
    description: "Fixing, installation, moving and more!",
    imageUrl:
      "https://images.unsplash.com/photo-1786295866816-89841e942221?fm=jpg&q=60&w=400&auto=format&fit=crop",
  },
  {
    id: "",
    title: "Cleaning",
    description: "Home, office tidy and spotless.",
    imageUrl:
      "https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=400&q=80",
  },
  {
    id: "",
    title: "Removals & Moving",
    description: "Packing, moving and setup.",
    imageUrl:
      "https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=400&q=80",
  },
  {
    id: "",
    title: "Gardening",
    description: "Lawn care, weeding and outdoor work.",
    imageUrl:
      "https://media.istockphoto.com/id/2207459890/photo/senior-man-watering-plants-in-a-garden.jpg?s=612x612&w=0&k=20&c=0EePjbUozD9E5EikFPfwwznUnBzgxis-RBJb8v_TVso=",
  },
  {
    id: "",
    title: "Painting",
    description: "Interior and exterior painting work.",
    imageUrl:
      "https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=400&q=80",
  },
  {
    id: "",
    title: "Plumbing",
    description: "Repairs, installation and leak fixes.",
    imageUrl:
      "https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=400&q=80",
  },
];

export function toPostTaskService(
  category: T_global_category,
): PostTaskService {
  const name = category.name.trim() || "Category";
  return {
    id: category.id,
    title: name,
    description: `Professional ${name} services near you.`,
    imageUrl: category.banner_url ?? "",
  };
}
