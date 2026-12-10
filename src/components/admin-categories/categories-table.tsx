import { UserTableHead } from "@/components/admin-users/user-table-head";
import { Table, TableBody, TableCell, TableRow } from "@/components/ui/table";
import type { T_admin_category } from "@/types/admin-category";
import { CategoryImage } from "./category-image";
import { CategoryRowActions } from "./category-row-actions";
import { CopyIdButton } from "@/components/admin-shared/copy-id-button";
import { CountBadge } from "./count-badge";

const COLUMNS = ["Category Name", "MCC", "Services", "Skills", "ID", "Action"];
const CELL = "px-4 py-3 sm:px-6";

type CategoriesTableProps = {
  categories: T_admin_category[];
  onView: (category: T_admin_category) => void;
  onEdit: (category: T_admin_category) => void;
  onDelete: (category: T_admin_category) => void;
};

const shortId = (id: string) => (id.length > 14 ? `${id.slice(0, 12)}…` : id);

/** Category rows: icon and name, MCC, counts, id and actions. */
export function CategoriesTable({
  categories,
  onView,
  onEdit,
  onDelete,
}: CategoriesTableProps) {
  return (
    <Table className="min-w-200">
      <UserTableHead columns={COLUMNS} />
      <TableBody>
        {categories.map((category) => (
          <TableRow key={category.id}>
            <TableCell className={CELL}>
              <div className="flex items-center gap-3">
                <CategoryImage
                  url={category.iconUrl}
                  className="size-8 shrink-0 rounded-md object-cover"
                />
                <span className="font-semibold text-foreground">
                  {category.name}
                </span>
              </div>
            </TableCell>
            <TableCell className={`${CELL} font-mono text-xs`}>
              {category.mcc || "-"}
            </TableCell>
            <TableCell className={CELL}>
              <CountBadge count={category.services.length} noun="service" />
            </TableCell>
            <TableCell className={CELL}>
              <CountBadge
                count={category.skills.length}
                noun="skill"
                className="bg-primary/10 text-primary"
              />
            </TableCell>
            <TableCell className={CELL}>
              <div className="flex items-center gap-1">
                <span
                  className="font-mono text-xs text-muted-foreground"
                  title={category.id}
                >
                  {shortId(category.id)}
                </span>
                <CopyIdButton
                  id={category.id}
                  label={`Copy ID of ${category.name}`}
                />
              </div>
            </TableCell>
            <TableCell className={CELL}>
              <CategoryRowActions
                name={category.name}
                onView={() => onView(category)}
                onEdit={() => onEdit(category)}
                onDelete={() => onDelete(category)}
              />
            </TableCell>
          </TableRow>
        ))}
      </TableBody>
    </Table>
  );
}
