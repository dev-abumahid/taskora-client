import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import {
  FEATURED_CATEGORY_QUERY,
  useGetAllPublicCategoryQuery,
} from "@/redux/apis/category.api";
import { PATHS } from "@/routes/paths";
import { LayoutGrid, MapPin, Search } from "lucide-react";
import { Controller, useForm } from "react-hook-form";
import { useNavigate } from "react-router";
import { HeroSearchField } from "./hero-search-field";

type HeroSearchValues = {
  categoryId: string;
  location: string;
};

const borderlessFieldClass =
  "h-6 w-full border-0 bg-transparent p-0 text-sm text-foreground shadow-none outline-none placeholder:text-muted-foreground focus-visible:ring-0 dark:bg-transparent";

/** Category + location search that opens Browse Services with the filters. */
export function HeroSearchForm() {
  const navigate = useNavigate();
  const { data, isLoading } = useGetAllPublicCategoryQuery(
    FEATURED_CATEGORY_QUERY,
  );
  const categories = data?.data ?? [];

  const { control, register, handleSubmit } = useForm<HeroSearchValues>({
    defaultValues: { categoryId: "", location: "" },
  });

  const onSubmit = ({ categoryId, location }: HeroSearchValues) => {
    const params = new URLSearchParams();
    if (categoryId) params.set("categoryId", categoryId);
    if (location.trim()) params.set("locationText", location.trim());
    const query = params.toString();
    navigate(`${PATHS.browseServices}${query ? `?${query}` : ""}`);
  };

  return (
    <form
      role="search"
      onSubmit={handleSubmit(onSubmit)}
      className="flex w-full flex-col divide-y rounded-xl border bg-card p-2 shadow-lg shadow-primary/5 md:flex-row md:items-center md:divide-x md:divide-y-0"
    >
      <HeroSearchField
        icon={LayoutGrid}
        label="Categories"
        htmlFor="hero-category"
      >
        <Controller
          control={control}
          name="categoryId"
          render={({ field }) => (
            <Select value={field.value} onValueChange={field.onChange}>
              <SelectTrigger
                id="hero-category"
                ref={field.ref}
                onBlur={field.onBlur}
                disabled={isLoading}
                className={`${borderlessFieldClass} justify-between data-placeholder:text-muted-foreground`}
              >
                <SelectValue
                  placeholder={isLoading ? "Loading…" : "Select category"}
                />
              </SelectTrigger>
              <SelectContent position="popper" className="max-h-72">
                {categories.map((category) => (
                  <SelectItem key={category.id} value={category.id}>
                    {category.name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          )}
        />
      </HeroSearchField>

      <HeroSearchField icon={MapPin} label="Location" htmlFor="hero-location">
        <input
          id="hero-location"
          type="text"
          autoComplete="address-level2"
          placeholder="Enter location"
          className={borderlessFieldClass}
          {...register("location")}
        />
      </HeroSearchField>

      <div className="p-2 md:pl-3">
        <Button type="submit" className="h-12 w-full px-6 font-semibold">
          <Search data-icon="inline-start" className="size-5" />
          Search
        </Button>
      </div>
    </form>
  );
}
