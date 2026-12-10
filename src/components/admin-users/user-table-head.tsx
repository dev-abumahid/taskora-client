import { TableHead, TableHeader, TableRow } from "@/components/ui/table";

/** Header row shared by the admin user tables. */
export function UserTableHead({ columns }: { columns: string[] }) {
  return (
    <TableHeader>
      <TableRow className="bg-muted/50 hover:bg-muted/50">
        {columns.map((column) => (
          <TableHead
            key={column}
            className="px-4 py-3 text-xs font-semibold text-muted-foreground sm:px-6 sm:text-sm"
          >
            {column}
          </TableHead>
        ))}
      </TableRow>
    </TableHeader>
  );
}
