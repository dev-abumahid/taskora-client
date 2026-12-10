import { FeedCategorySelect } from "@/components/provider-feed/feed-category-select";
import { PRICE_BOUNDS } from "@/components/provider-feed/feed-filters";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUpdateJobMutation } from "@/redux/apis/seeker.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import type { T_service_detail } from "@/types/seeker";
import { LoaderCircle, Pencil } from "lucide-react";
import { useState } from "react";
import { Controller, FormProvider, useForm, useWatch } from "react-hook-form";
import { EditScheduleFields } from "./edit-schedule-fields";
import {
  toEditValues,
  toUpdateBody,
  type EditServiceValues,
} from "./edit-service-values";
import { FormField } from "./form-field";
import { ImagePickerField } from "./image-picker-field";

type EditServiceDialogProps = {
  service: T_service_detail;
};

function validateBudget(value: string) {
  if (!value.trim()) return "Budget is required.";
  const budget = Number(value);
  if (!Number.isFinite(budget)) return "Please enter a valid Budget amount.";
  if (budget < PRICE_BOUNDS.min || budget > PRICE_BOUNDS.max) {
    return `Budget must be between $${PRICE_BOUNDS.min} and $${PRICE_BOUNDS.max}.`;
  }
  return true;
}

/**
 * Pencil button and dialog to edit a posted service (PUT /jobs/{id}).
 * New photos are uploaded first. The budget is locked once it has bids.
 */
export function EditServiceDialog({ service }: EditServiceDialogProps) {
  const [open, setOpen] = useState(false);
  const [uploadFiles, upload] = useUploadFilesMutation();
  const [updateJob, update] = useUpdateJobMutation();
  const form = useForm<EditServiceValues>({
    defaultValues: toEditValues(service),
  });
  const {
    control,
    register,
    handleSubmit,
    reset,
    setValue,
    formState: { errors },
  } = form;
  const [photoUrls, newPhotos] = useWatch({
    control,
    name: ["photoUrls", "newPhotos"],
  });
  const budgetLocked = service.status !== "posted";
  const initialStart = toEditValues(service).startDate;
  const isSaving = upload.isLoading || update.isLoading;
  const formId = `edit-service-${service.id}`;

  const onOpenChange = (next: boolean) => {
    if (next) {
      reset(toEditValues(service));
      upload.reset();
      update.reset();
    }
    setOpen(next);
  };

  const onSubmit = handleSubmit(async (values) => {
    let uploadedUrls: string[] = [];
    if (values.newPhotos.length > 0) {
      const uploaded = await uploadFiles({
        files: values.newPhotos,
        folder: "jobs",
      });
      if ("error" in uploaded) return;
      uploadedUrls = (uploaded.data ?? []).map((file) => file.url);
    }
    const result = await updateJob({
      jobId: service.id,
      body: toUpdateBody(values, uploadedUrls),
    });
    if (!("error" in result)) setOpen(false);
  });

  const apiError = upload.error ?? update.error;

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button
          type="button"
          variant="ghost"
          size="icon"
          aria-label="Edit service"
        >
          <Pencil />
        </Button>
      </DialogTrigger>
      <DialogContent className="max-h-[90dvh] overflow-y-auto sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Edit Service</DialogTitle>
          <DialogDescription className="sr-only">
            Change the details of your service request.
          </DialogDescription>
        </DialogHeader>

        <FormProvider {...form}>
          <form
            id={formId}
            noValidate
            onSubmit={(event) => void onSubmit(event)}
            className="flex flex-col gap-5"
          >
            <FormField
              label="Service Title"
              htmlFor="edit-title"
              required
              error={errors.title?.message}
            >
              <Input
                id="edit-title"
                maxLength={160}
                placeholder="e.g. Deep Clean 3-Bedroom House"
                className="h-11"
                aria-invalid={Boolean(errors.title)}
                {...register("title", {
                  validate: (value) =>
                    value.trim().length > 0 || "Service title is required",
                })}
              />
            </FormField>

            <FormField
              label="Description"
              htmlFor="edit-description"
              required
              error={errors.description?.message}
            >
              <Textarea
                id="edit-description"
                rows={5}
                maxLength={2000}
                placeholder="e.g. Looking for a reliable cleaner to deep clean our three-bedroom apartment…"
                className="min-h-28"
                aria-invalid={Boolean(errors.description)}
                {...register("description", {
                  validate: (value) =>
                    value.trim().length > 0 || "Description is required",
                })}
              />
            </FormField>

            <div className="grid gap-4 sm:grid-cols-2">
              <Controller
                control={control}
                name="categoryId"
                rules={{ required: "Category is required" }}
                render={({ field, fieldState }) => (
                  <FormField
                    label="Category"
                    required
                    error={fieldState.error?.message}
                  >
                    <FeedCategorySelect
                      value={field.value || undefined}
                      onChange={(id) => field.onChange(id ?? "")}
                    />
                  </FormField>
                )}
              />
              <FormField
                label="Budget"
                htmlFor="edit-budget"
                required
                error={errors.budget?.message}
              >
                <Input
                  id="edit-budget"
                  inputMode="decimal"
                  placeholder="e.g. $125"
                  disabled={budgetLocked}
                  className="h-11"
                  aria-invalid={Boolean(errors.budget)}
                  {...register("budget", {
                    validate: (value) => budgetLocked || validateBudget(value),
                  })}
                />
              </FormField>
            </div>

            <EditScheduleFields minStartDate={initialStart} />

            <FormField
              label="Location"
              htmlFor="edit-location"
              required
              error={errors.locationText?.message}
            >
              <Input
                id="edit-location"
                placeholder="e.g. Surry Hills, NSW"
                className="h-11"
                aria-invalid={Boolean(errors.locationText)}
                {...register("locationText", {
                  validate: (value) =>
                    value.trim().length > 0 || "Location is required",
                })}
              />
            </FormField>

            <ImagePickerField
              label="Photos"
              urls={photoUrls}
              onUrlsChange={(urls) =>
                setValue("photoUrls", urls, { shouldDirty: true })
              }
              files={newPhotos}
              onFilesChange={(files) =>
                setValue("newPhotos", files, { shouldDirty: true })
              }
            />

            {apiError && (
              <p role="alert" className="text-sm text-destructive">
                {getApiErrorMessage(apiError, "Could not save your changes.")}
              </p>
            )}
          </form>
        </FormProvider>

        <DialogFooter className="gap-3 sm:gap-3">
          <DialogClose asChild>
            <Button type="button" variant="outline" className="h-11 sm:flex-1">
              Cancel
            </Button>
          </DialogClose>
          <Button
            type="submit"
            form={formId}
            disabled={isSaving}
            className="h-11 sm:flex-1"
          >
            {isSaving && <LoaderCircle className="animate-spin" aria-hidden />}
            Save Changes
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
