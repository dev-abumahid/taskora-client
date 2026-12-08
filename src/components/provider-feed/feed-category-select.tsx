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
import { cn } from "cn";

/** Radix Select can't use "" as a value. */
const ALL = "all";

type FeedCategorySelectProps = {
  value: string | undefined;
  onChange: (categoryId: string | undefined) => void;
  className?: string;
};

export function FeedCategorySelect({
  value,
  onChange,
  className,
}: FeedCategorySelectProps) {
  const { data } = useGetAllPublicCategoryQuery(ALL_CATEGORY_QUERY);
  const categories = data?.data ?? [];

  return (
    <Select
      value={value || ALL}
      onValueChange={(next) => onChange(next === ALL ? undefined : next)}
    >
      <SelectTrigger
        aria-label="Category"
        className={cn("w-full data-[size=default]:h-11", className)}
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
  );
}
