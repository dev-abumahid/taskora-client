import { Badge } from "@/components/ui/badge";

type CountBadgeProps = {
  count: number;
  noun: string;
  className?: string;
};

/** "3 services" style pill, or a dash for none. */
export function CountBadge({ count, noun, className }: CountBadgeProps) {
  if (count === 0) return <span className="text-muted-foreground">-</span>;
  return (
    <Badge variant="secondary" className={className}>
      {count} {count === 1 ? noun : `${noun}s`}
    </Badge>
  );
}
