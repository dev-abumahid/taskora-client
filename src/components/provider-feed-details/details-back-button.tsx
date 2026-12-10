import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { ArrowLeft } from "lucide-react";
import { useNavigate } from "react-router";

/** Back to the previous page, or to `fallback` (the feed) when opened directly. */
export function DetailsBackButton({
  fallback = PATHS.providerFeed,
}: {
  fallback?: string;
}) {
  const navigate = useNavigate();

  const goBack = () => {
    const historyIndex = (window.history.state as { idx?: number } | null)?.idx;
    if (historyIndex) navigate(-1);
    else navigate(fallback);
  };

  return (
    <Button
      variant="outline"
      size="icon"
      onClick={goBack}
      aria-label="Go back"
      className="rounded-full"
    >
      <ArrowLeft />
    </Button>
  );
}
