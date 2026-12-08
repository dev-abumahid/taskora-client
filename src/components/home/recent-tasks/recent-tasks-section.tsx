import { Button } from "@/components/ui/button";
import { useGetAllPublicJobQuery } from "@/redux/apis/job.api";
import { PATHS } from "@/routes/paths";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router";
import { AutoCarousel } from "../shared/auto-carousel";
import { CardSkeletonRow } from "../shared/card-skeleton-row";
import { QueryState } from "@/components/shared/query-state";
import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { TaskCard } from "@/components/shared/task-card";
import { useTaskLink } from "@/hooks/use-task-link";

const CARD_WIDTH = "w-67.5 sm:w-70";

/** Auto-scrolling carousel of the most recently posted public tasks. */
export function RecentTasksSection() {
  const { data, isLoading, isError, refetch } = useGetAllPublicJobQuery({
    limit: 30,
  });
  const getTaskLink = useTaskLink();
  const jobs = data?.data?.items ?? [];

  return (
    <SectionContainer
      className="bg-accent lg:py-10"
      innerClassName="flex flex-col gap-8"
    >
      <SectionHeading
        eyebrow="Recent Tasks"
        title="Currently Posted "
        highlight="Services"
        description="Tasks posted by people near you"
        align="center"
      />

      <QueryState
        isLoading={isLoading}
        isError={isError}
        isEmpty={jobs.length === 0}
        onRetry={refetch}
        loading={<CardSkeletonRow cardClassName={`h-50 ${CARD_WIDTH}`} />}
        errorMessage="Failed to load tasks"
        emptyMessage="No tasks posted yet."
      >
        <AutoCarousel
          ariaLabel="Recently posted tasks"
          items={jobs}
          getKey={(job) => job.id}
          itemClassName={CARD_WIDTH}
          renderItem={(job) => <TaskCard job={job} to={getTaskLink(job.id)} />}
        />

        <Button
          asChild
          variant="outline"
          className="h-10 w-full self-center border-primary px-5 text-xs font-extrabold text-primary hover:bg-primary/10 hover:text-primary sm:w-auto dark:border-primary"
        >
          <Link to={PATHS.browseServices}>
            View all tasks
            <ArrowRight data-icon="inline-end" />
          </Link>
        </Button>
      </QueryState>
    </SectionContainer>
  );
}
