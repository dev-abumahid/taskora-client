import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import {
  ALL_CATEGORY_QUERY,
  useGetAllPublicCategoryQuery,
} from "@/redux/apis/category.api";
import { MapPin, Search } from "lucide-react";
import { useEffect } from "react";
import { Controller, useForm } from "react-hook-form";
import { ALL, PRICE_RANGES, type ServiceFilters } from "./service-filters";

type ServicesFilterBarProps = {
  filters: ServiceFilters;
  onChange: (filters: Partial<ServiceFilters>) => void;
};

const fieldClass = "h-12 bg-card text-sm dark:bg-card";

/**
 * Search, location, category and price filters. Text fields apply on submit
 * (Enter or the Search button); the selects apply as soon as they change.
 */
export function ServicesFilterBar({
  filters,
  onChange,
}: ServicesFilterBarProps) {
  const { data: categoryData } =
    useGetAllPublicCategoryQuery(ALL_CATEGORY_QUERY);
  const categories = categoryData?.data ?? [];

  const { control, register, handleSubmit, reset } = useForm<ServiceFilters>({
    defaultValues: filters,
  });

  // Keep the form in sync when the URL changes (e.g. a new hero search).
  useEffect(() => reset(filters), [filters, reset]);

  const applySelect = (key: "categoryId" | "price", value: string) =>
    onChange({ [key]: value === ALL ? "" : value });

  return (
    <form
      role="search"
      aria-label="Filter services"
      onSubmit={handleSubmit(({ search, locationText }) =>
        onChange({ search, locationText }),
      )}
      className="grid gap-3 sm:grid-cols-2 lg:grid-cols-[3fr_2fr_2fr_2fr_auto]"
    >
      <div className="relative sm:col-span-2 lg:col-span-1">
        <Search
          className="pointer-events-none absolute top-1/2 left-3 size-5 -translate-y-1/2 text-muted-foreground"
          aria-hidden
        />
        <Input
          type="search"
          placeholder="Search"
          aria-label="Search services"
          className={`${fieldClass} pl-10`}
          {...register("search")}
        />
      </div>

      <div className="relative">
        <MapPin
          className="pointer-events-none absolute top-1/2 left-3 size-5 -translate-y-1/2 text-muted-foreground"
          aria-hidden
        />
        <Input
          placeholder="Location"
          aria-label="Location"
          autoComplete="address-level2"
          className={`${fieldClass} pl-10`}
          {...register("locationText")}
        />
      </div>

      <Controller
        control={control}
        name="categoryId"
        render={({ field }) => (
          <Select
            value={field.value || ALL}
            onValueChange={(value) => {
              field.onChange(value === ALL ? "" : value);
              applySelect("categoryId", value);
            }}
          >
            <SelectTrigger
              ref={field.ref}
              aria-label="Category"
              className={`${fieldClass} w-full data-[size=default]:h-12`}
            >
              <SelectValue placeholder="Category" />
            </SelectTrigger>
            <SelectContent position="popper" className="max-h-72">
              <SelectItem value={ALL}>All categories</SelectItem>
              {categories.map((category) => (
                <SelectItem key={category.id} value={category.id}>
                  {category.name}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        )}
      />

      <Controller
        control={control}
        name="price"
        render={({ field }) => (
          <Select
            value={field.value || ALL}
            onValueChange={(value) => {
              field.onChange(value === ALL ? "" : value);
              applySelect("price", value);
            }}
          >
            <SelectTrigger
              ref={field.ref}
              aria-label="Price range"
              className={`${fieldClass} w-full data-[size=default]:h-12`}
            >
              <SelectValue placeholder="Price range" />
            </SelectTrigger>
            <SelectContent position="popper">
              <SelectItem value={ALL}>All prices</SelectItem>
              {PRICE_RANGES.map((range) => (
                <SelectItem key={range.value} value={range.value}>
                  {range.label}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        )}
      />

      <Button
        type="submit"
        className="h-12 px-6 font-semibold sm:col-span-2 lg:col-span-1"
      >
        <Search data-icon="inline-start" />
        Search
      </Button>
    </form>
  );
}
