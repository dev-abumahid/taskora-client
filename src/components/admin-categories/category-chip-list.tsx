import { Badge } from "@/components/ui/badge";

type CategoryChipListProps = {
  title: string;
  items: string[];
  emptyMessage: string;
};

/** A titled list of services or skills as chips. */
export function CategoryChipList({
  title,
  items,
  emptyMessage,
}: CategoryChipListProps) {
  return (
    <section className="space-y-2">
      <h3 className="text-sm font-semibold text-foreground">
        {title}
        {items.length > 0 && (
          <span className="ml-1 font-normal text-muted-foreground">
            ({items.length})
          </span>
        )}
      </h3>
      {items.length === 0 ? (
        <p className="text-sm text-muted-foreground italic">{emptyMessage}</p>
      ) : (
        <ul className="flex flex-wrap gap-2">
          {items.map((item, index) => (
            <li key={`${item}-${index}`}>
              <Badge
                variant="outline"
                className="h-auto py-1 whitespace-normal"
              >
                {item}
              </Badge>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
