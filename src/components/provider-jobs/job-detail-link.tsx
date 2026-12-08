import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import { cn } from "cn";
import { Link } from "react-router";

type JobDetailLinkProps = {
  jobId: string;
  jobTitle: string;
  className?: string;
};

/** Outlined "View Detail" button; opens the job's details. */
export function JobDetailLink({
  jobId,
  jobTitle,
  className,
}: JobDetailLinkProps) {
  return (
    <Button
      asChild
      variant="outline"
      className={cn(
        "h-10 w-full border-foreground font-semibold sm:w-38",
        className,
      )}
    >
      <Link
        to={PATHS.providerFeedDetails(jobId)}
        aria-label={`View detail: ${jobTitle}`}
      >
        View Detail
      </Link>
    </Button>
  );
}
