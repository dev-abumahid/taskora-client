import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { PATHS } from "@/routes/paths";
import { ExternalLink, MoreHorizontal, Pencil, Trash2 } from "lucide-react";
import { Link } from "react-router";

type BlogRowMenuProps = {
  id: string;
  title: string;
  onEdit: () => void;
  onDelete: () => void;
};

/** Edit, view on the blog, and delete. */
export function BlogRowMenu({ id, title, onEdit, onDelete }: BlogRowMenuProps) {
  return (
    <DropdownMenu modal={false}>
      <DropdownMenuTrigger asChild>
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label={`Actions for ${title}`}
          className="text-muted-foreground"
        >
          <MoreHorizontal />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-44">
        <DropdownMenuItem onSelect={onEdit}>
          <Pencil aria-hidden />
          Edit
        </DropdownMenuItem>
        <DropdownMenuItem asChild>
          <Link to={PATHS.blogArticle(id)} target="_blank" rel="noreferrer">
            <ExternalLink aria-hidden />
            View article
          </Link>
        </DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" onSelect={onDelete}>
          <Trash2 aria-hidden />
          Delete
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
