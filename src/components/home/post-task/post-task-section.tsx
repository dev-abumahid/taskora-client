import { Button } from "@/components/ui/button";
import { PATHS } from "@/routes/paths";
import {
  ArrowRight,
  NotebookPen,
  SlidersHorizontal,
  Users,
} from "lucide-react";
import { Link } from "react-router";
import { SectionContainer } from "@/components/shared/section-container";
import { SectionHeading } from "@/components/shared/section-heading";
import { PostTaskServiceGrid } from "./post-task-service-grid";

const STEPS = [
  { icon: NotebookPen, text: "Describe What You Need" },
  { icon: SlidersHorizontal, text: "Set Your Budget" },
  { icon: Users, text: "Pick the best Tasker" },
];

/** "Post your first task in minutes" intro with popular service cards. */
export function PostTaskSection() {
  return (
    <SectionContainer
      className="bg-card"
      innerClassName="grid gap-10 lg:grid-cols-10 lg:gap-14"
    >
      <div className="flex flex-col items-start gap-6 lg:col-span-4">
        <SectionHeading
          eyebrow="Post a Task"
          title="Post your First Task in "
          highlight="Minutes"
          description="Turn your to-do list into done. Post a task and choose the right person for the job."
        />

        <ul className="flex flex-col gap-4">
          {STEPS.map(({ icon: Icon, text }) => (
            <li key={text} className="flex items-center gap-3">
              <span className="flex size-9.5 shrink-0 items-center justify-center rounded-full bg-accent text-primary">
                <Icon className="size-5" aria-hidden />
              </span>
              <span className="text-base font-semibold text-foreground">
                {text}
              </span>
            </li>
          ))}
        </ul>

        <Button
          asChild
          className="h-10.5 w-full rounded-full px-6 font-semibold sm:w-auto"
        >
          <Link to={PATHS.postTask}>
            Post your task
            <ArrowRight data-icon="inline-end" />
          </Link>
        </Button>
      </div>

      <div className="lg:col-span-6">
        <PostTaskServiceGrid />
      </div>
    </SectionContainer>
  );
}
