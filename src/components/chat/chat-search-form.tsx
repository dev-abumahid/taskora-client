import { Input } from "@/components/ui/input";
import { Search } from "lucide-react";
import { useForm } from "react-hook-form";

type ChatSearchFormProps = {
  defaultValue: string;
  onSearch: (search: string) => void;
};

/** Searches all three lists; runs on Enter, like the Flutter search bar. */
export function ChatSearchForm({
  defaultValue,
  onSearch,
}: ChatSearchFormProps) {
  const { register, handleSubmit } = useForm<{ search: string }>({
    defaultValues: { search: defaultValue },
  });

  return (
    <form
      role="search"
      onSubmit={handleSubmit(({ search }) => onSearch(search.trim()))}
      className="relative"
    >
      <Search
        className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
        aria-hidden
      />
      <Input
        type="search"
        placeholder="Search"
        aria-label="Search messages"
        className="h-10 rounded-xl bg-accent pl-9 dark:bg-accent"
        {...register("search")}
      />
    </form>
  );
}
