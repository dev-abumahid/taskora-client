import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { Eye, Plus } from "lucide-react";
import { Link } from "react-router";

/** "Blog articles" with View blog and New article. */
export function AdminBlogHeader({ onNew }: { onNew: () => void }) {
  return (
    <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Blog articles</h1>
        <p className="text-sm text-muted-foreground">
          Write, edit and remove the articles published on the blog.
        </p>
      </div>
      <div className="flex flex-wrap gap-2">
        <Button
          asChild
          variant="outline"
          size="lg"
          className="flex-1 sm:flex-none"
        >
          <Link to={PATHS.blog} target="_blank" rel="noreferrer">
            <Eye aria-hidden />
            View blog
          </Link>
        </Button>
        <Button
          type="button"
          size="lg"
          className="flex-1 sm:flex-none"
          onClick={onNew}
        >
          <Plus aria-hidden />
          New article
        </Button>
      </div>
    </div>
  );
}
