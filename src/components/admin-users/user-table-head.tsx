import { TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { cn } from "@/lib/utils";

type UserTableHeadProps = {
  columns: string[];
  /** Narrower side padding below 2xl, for wide tables with many columns. */
  dense?: boolean;
};

/** Header row shared by the admin user tables. */
export function UserTableHead({ columns, dense = false }: UserTableHeadProps) {
  return (
    <TableHeader>
      <TableRow className="bg-muted/50 hover:bg-muted/50">
        {columns.map((column) => (
          <TableHead
            key={column}
            className={cn(
              "px-4 py-3 text-xs font-semibold text-muted-foreground sm:text-sm",
              dense ? "2xl:px-6" : "sm:px-6",
            )}
          >
            {column}
          </TableHead>
        ))}
      </TableRow>
    </TableHeader>
  );
}
