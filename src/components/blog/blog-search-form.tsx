import { Button } from "@/components/ui/button";
import { Search } from "lucide-react";
import { useEffect } from "react";
import { useForm } from "react-hook-form";

type BlogSearchFormProps = {
  defaultValue: string;
  onSearch: (search: string) => void;
};

type SearchValues = { search: string };

/** Pill-shaped search box from the blog hero. */
export function BlogSearchForm({
  defaultValue,
  onSearch,
}: BlogSearchFormProps) {
  const { register, handleSubmit, reset } = useForm<SearchValues>({
    defaultValues: { search: defaultValue },
  });

  // Keep the box in step when the URL changes (e.g. back/forward).
  useEffect(() => reset({ search: defaultValue }), [defaultValue, reset]);

  return (
    <form
      role="search"
      onSubmit={handleSubmit(({ search }) => onSearch(search.trim()))}
      className="flex h-13.5 w-full max-w-140 items-center gap-2.5 rounded-full border bg-card py-1.25 pr-1.25 pl-5 shadow-lg shadow-primary/5 focus-within:border-primary lg:h-15"
    >
      <Search className="size-5 shrink-0 text-muted-foreground" aria-hidden />
      <label htmlFor="blog-search" className="sr-only">
        Search blog articles
      </label>
      <input
        id="blog-search"
        type="search"
        placeholder="Search blog articles..."
        autoComplete="off"
        className="min-w-0 flex-1 bg-transparent text-base text-foreground outline-none placeholder:text-muted-foreground"
        {...register("search")}
      />
      <Button
        type="submit"
        className="h-11 shrink-0 rounded-full px-5 text-[0.95rem] font-bold hover:shadow-lg hover:shadow-primary/25 lg:h-12.5 lg:px-8 lg:text-base"
      >
        Search
      </Button>
    </form>
  );
}
