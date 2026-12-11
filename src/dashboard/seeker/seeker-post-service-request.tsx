import { AuthErrorAlert } from "@/components/auth/auth-error-alert";
import { BudgetLocationFields } from "@/components/post-task/budget-location-fields";
import { postTaskDraft } from "@/components/post-task/post-task-draft";
import type { PostTaskFormValues } from "@/components/post-task/post-task-options";
import { buildTaskPreview } from "@/components/post-task/post-task-request";
import { ScheduleFields } from "@/components/post-task/schedule-fields";
import { TaskDetailsFields } from "@/components/post-task/task-details-fields";
import {
  TaskPreviewDialog,
  type TaskPreview,
} from "@/components/post-task/task-preview-dialog";
import { StatusNotice } from "@/components/shared/status-notice";
import { Button } from "@/components/ui/button";
import { usePostTaskSubmit } from "@/hooks/use-post-task-submit";
import { useAppSelector } from "@/redux/hooks";
import { PATHS } from "@/routes/paths";
import { ChevronRight, Loader2 } from "lucide-react";
import { useState } from "react";
import { FormProvider, useForm } from "react-hook-form";
import { Link, useNavigate } from "react-router";

const SUCCESS_MESSAGE = "Your job has been posted successfully!";

/** "Request for Service" (post_task_page.dart); guests sign in on posting. */
export default function SeekerPostServiceRequestPage() {
  const navigate = useNavigate();
  const isAuthenticated = useAppSelector((state) =>
    Boolean(state.auth.accessToken),
  );
  const form = useForm<PostTaskFormValues>({
    // A guest's draft comes back after they sign in.
    defaultValues: postTaskDraft.load(),
  });
  const { submit, isBusy } = usePostTaskSubmit();
  const [preview, setPreview] = useState<TaskPreview | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);

  const openPreview = (values: PostTaskFormValues) => {
    setError(null);
    setPreview(buildTaskPreview(values));
  };

  const postRequest = async () => {
    setPreview(null);
    const values = form.getValues();

    if (!isAuthenticated) {
      postTaskDraft.save(values);
      const params = new URLSearchParams({
        redirectTo: PATHS.postTask,
        role: "seeker",
      });
      navigate(`${PATHS.login}?${params}`);
      return;
    }

    const submitError = await submit(values);
    if (submitError) {
      setError(submitError);
      return;
    }
    postTaskDraft.clear();
    setSuccess(SUCCESS_MESSAGE);
    await new Promise((resolve) => setTimeout(resolve, 2000));
    navigate(PATHS.seekerRequestedServices);
  };

  return (
    <section className="mx-auto w-full max-w-195 px-4 py-6 sm:px-6 lg:px-0 lg:py-8">
      <h1 className="text-[28px] leading-tight font-bold text-foreground">
        Request for Service
      </h1>
      <p className="mt-1 text-sm text-muted-foreground">
        Describe what you need done and let providers come to you.
      </p>

      <FormProvider {...form}>
        <form
          noValidate
          onSubmit={form.handleSubmit(openPreview)}
          className="mt-8"
        >
          <div className="flex flex-col gap-6 lg:rounded-xl lg:border lg:border-border lg:bg-card lg:p-8 lg:shadow-sm">
            <TaskDetailsFields />
            <ScheduleFields />
            <BudgetLocationFields />
          </div>

          <div className="mt-6 flex flex-col gap-3 empty:hidden">
            <AuthErrorAlert message={error} />
            <StatusNotice
              message={success}
              onDismiss={() => setSuccess(null)}
            />
          </div>

          <div className="mt-8 flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
            <Button
              asChild
              variant="outline"
              className="h-12 rounded-lg text-base lg:w-35"
            >
              <Link to={isAuthenticated ? PATHS.seekerHome : PATHS.home}>
                Cancel
              </Link>
            </Button>
            <Button
              type="submit"
              disabled={isBusy || success !== null}
              className="h-12 rounded-lg text-base font-semibold lg:w-55"
            >
              {isBusy && (
                <Loader2 className="size-5 animate-spin" aria-hidden />
              )}
              Preview Request
              {!isBusy && <ChevronRight className="size-5" aria-hidden />}
            </Button>
          </div>
        </form>
      </FormProvider>

      <TaskPreviewDialog
        preview={preview}
        onClose={() => setPreview(null)}
        onConfirm={() => void postRequest()}
      />
    </section>
  );
}
