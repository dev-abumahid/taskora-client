import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowLeft } from "lucide-react";
import { useNavigate } from "react-router";

type PageHeaderProps = {
  title: string;
  subtitle: string;
};

/** Page title with a back button (desktop only, as in the Flutter app). */
export function PageHeader({ title, subtitle }: PageHeaderProps) {
  const navigate = useNavigate();

  const goBack = () => {
    // React Router stores the history index; 0 means this is the first page.
    const historyIndex = (window.history.state as { idx?: number } | null)?.idx;
    if (historyIndex) navigate(-1);
    else navigate(PATHS.home);
  };

  return (
    <div className="flex items-start gap-3">
      <Button
        variant="outline"
        size="icon-lg"
        onClick={goBack}
        aria-label="Go back"
        className="mt-1 hidden rounded-full lg:inline-flex"
      >
        <ArrowLeft className="size-5" />
      </Button>
      <div className="flex flex-col gap-2">
        <h1 className="text-3xl font-bold tracking-tight text-foreground sm:text-4xl">
          {title}
        </h1>
        <p className="text-base text-muted-foreground sm:text-lg">{subtitle}</p>
      </div>
    </div>
  );
}
