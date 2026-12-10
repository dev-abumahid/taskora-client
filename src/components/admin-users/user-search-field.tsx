import { Input } from "@/components/ui/input";
import { Search } from "lucide-react";
import { useEffect } from "react";
import { useForm } from "react-hook-form";

type UserSearchFieldProps = {
  defaultValue: string;
  onSearch: (search: string) => void;
  label: string;
  placeholder?: string;
};

/** Searches on Enter, like the Flutter search bar; clearing the box resets it. */
export function UserSearchField({
  defaultValue,
  onSearch,
  label,
  placeholder = "Search by name or email",
}: UserSearchFieldProps) {
  const { register, handleSubmit, reset } = useForm<{ search: string }>({
    defaultValues: { search: defaultValue },
  });

  // Keep the box in step when the URL changes (e.g. back/forward).
  useEffect(() => reset({ search: defaultValue }), [defaultValue, reset]);

  return (
    <form
      role="search"
      onSubmit={handleSubmit(({ search }) => onSearch(search.trim()))}
      className="relative w-full sm:max-w-md"
    >
      <Search
        className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
        aria-hidden
      />
      <Input
        type="search"
        placeholder={placeholder}
        aria-label={label}
        autoComplete="off"
        className="h-10 bg-card pl-9"
        {...register("search", {
          onChange: (event: React.ChangeEvent<HTMLInputElement>) => {
            if (!event.target.value && defaultValue) onSearch("");
          },
        })}
      />
    </form>
  );
}
