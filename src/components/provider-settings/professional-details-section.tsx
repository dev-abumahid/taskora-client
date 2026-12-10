import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  ALL_CATEGORY_QUERY,
  useGetAllPublicCategoryQuery,
} from "@/redux/apis/category.api";
import {
  useGetProfessionalDetailsQuery,
  useSaveProfessionalDetailsMutation,
} from "@/redux/apis/provider-settings.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import { LoaderCircle, Upload, X } from "lucide-react";
import { useEffect, useState, type ChangeEvent } from "react";
import { useForm } from "react-hook-form";
import {
  JobTypeSkillsSection,
  type JobTypeSkillGroup,
} from "./job-type-skills-section";
import { SettingsAlert, SettingsCard } from "./settings-card";

type ProfessionalFormValues = {
  ratePerHourWeekday: string;
  ratePerHourWeekend: string;
  ratePerHourHoliday: string;
  subscriptionRate1Month: string;
  subscriptionRate3Months: string;
  subscriptionRate6Months: string;
  education: string;
  yearsOfExperience: string;
  bio: string;
};

const toNum = (v: string) => {
  const n = Number.parseFloat(v.trim());
  return Number.isNaN(n) ? undefined : n;
};

/** Provider's services, Primary/Secondary Job Types & Skills, rates, experience, bio, and portfolio. */
export function ProfessionalDetailsSection({
  isProfileComplete,
}: {
  isProfileComplete: boolean;
}) {
  const { data: details, isLoading } = useGetProfessionalDetailsQuery();
  const { data: categoriesRes } =
    useGetAllPublicCategoryQuery(ALL_CATEGORY_QUERY);
  const categories = categoriesRes?.data ?? [];

  const [jobTypeGroups, setJobTypeGroups] = useState<JobTypeSkillGroup[]>([
    { categoryId: "", skillIds: [] },
  ]);
  const [attachmentUrls, setAttachmentUrls] = useState<string[]>([]);
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const [saveDetails, { isLoading: isSaving }] =
    useSaveProfessionalDetailsMutation();
  const [uploadFiles, { isLoading: isUploading }] = useUploadFilesMutation();

  const { register, handleSubmit, reset } = useForm<ProfessionalFormValues>({
    defaultValues: {
      ratePerHourWeekday: "",
      ratePerHourWeekend: "",
      ratePerHourHoliday: "",
      subscriptionRate1Month: "",
      subscriptionRate3Months: "",
      subscriptionRate6Months: "",
      education: "",
      yearsOfExperience: "",
      bio: "",
    },
  });

  useEffect(() => {
    if (!details) return;
    if (details.categoryIds.length > 0) {
      const links = details.skillLinks ?? [];
      const hasLinkedCategories = links.some((l) => Boolean(l.categoryId));
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setJobTypeGroups(
        details.categoryIds.map((catId) => ({
          categoryId: catId,
          skillIds: hasLinkedCategories
            ? links.filter((l) => l.categoryId === catId).map((l) => l.id)
            : details.skillIds,
        })),
      );
    } else {
      setJobTypeGroups([{ categoryId: "", skillIds: [] }]);
    }

    setAttachmentUrls(details.attachments.map((a) => a.url));
    reset({
      ratePerHourWeekday: details.ratePerHourWeekday?.toString() ?? "",
      ratePerHourWeekend: details.ratePerHourWeekend?.toString() ?? "",
      ratePerHourHoliday: details.ratePerHourHoliday?.toString() ?? "",
      subscriptionRate1Month: details.subscriptionRate1Month?.toString() ?? "",
      subscriptionRate3Months:
        details.subscriptionRate3Months?.toString() ?? "",
      subscriptionRate6Months:
        details.subscriptionRate6Months?.toString() ?? "",
      education: details.education,
      yearsOfExperience: details.yearsOfExperience?.toString() ?? "",
      bio: details.bio,
    });
  }, [details, reset]);

  const handleUploadAttachments = async (e: ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files ?? []);
    if (files.length === 0) return;
    setFeedback(null);
    try {
      const uploaded = await uploadFiles({
        files,
        folder: "profile",
      }).unwrap();
      setAttachmentUrls((prev) => [
        ...prev,
        ...uploaded.map((item) => item.url),
      ]);
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to upload portfolio files.",
        ),
      });
    }
  };

  const onSubmit = async (values: ProfessionalFormValues) => {
    setFeedback(null);

    const categoryIds = Array.from(
      new Set(jobTypeGroups.map((g) => g.categoryId).filter(Boolean)),
    );
    const skillIds = Array.from(
      new Set(
        jobTypeGroups
          .filter((g) => Boolean(g.categoryId))
          .flatMap((g) => g.skillIds)
          .filter(Boolean),
      ),
    );

    if (categoryIds.length === 0) {
      setFeedback({
        type: "error",
        message: "Please select at least one Job Type.",
      });
      return;
    }
    if (skillIds.length === 0) {
      setFeedback({
        type: "error",
        message: "Please select at least one Skill.",
      });
      return;
    }

    try {
      const message = await saveDetails({
        isEdit: Boolean(details?.exists),
        payload: {
          categoryIds,
          skillIds,
          ratePerHourWeekday: toNum(values.ratePerHourWeekday),
          ratePerHourWeekend: toNum(values.ratePerHourWeekend),
          ratePerHourHoliday: toNum(values.ratePerHourHoliday),
          subscriptionRate1Month: toNum(values.subscriptionRate1Month),
          subscriptionRate3Months: toNum(values.subscriptionRate3Months),
          subscriptionRate6Months: toNum(values.subscriptionRate6Months),
          education: values.education.trim(),
          yearsOfExperience: toNum(values.yearsOfExperience),
          bio: values.bio.trim(),
          attachments: attachmentUrls.map((url, sortOrder) => ({
            url,
            sortOrder,
          })),
        },
      }).unwrap();
      setFeedback({ type: "success", message });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to save professional details.",
        ),
      });
    }
  };

  if (isLoading) {
    return (
      <SettingsCard title="Professional Details">
        <div className="space-y-3" aria-busy="true">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-24 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      </SettingsCard>
    );
  }

  return (
    <SettingsCard
      title="Professional Details"
      description="Job types, skills, rates, and portfolio."
    >
      <form
        noValidate
        onSubmit={handleSubmit(onSubmit)}
        className="flex flex-col gap-5"
      >
        {/* Education & Experience */}
        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          <div className="flex flex-col gap-1">
            <label className="text-xs font-semibold text-foreground">
              Education
            </label>
            <Input
              placeholder="e.g. Bachelor of Engineering"
              disabled={!isProfileComplete || isSaving}
              {...register("education")}
            />
          </div>
          <div className="flex flex-col gap-1">
            <label className="text-xs font-semibold text-foreground">
              Years of Experience
            </label>
            <Input
              type="number"
              min={0}
              placeholder="e.g. 5"
              disabled={!isProfileComplete || isSaving}
              {...register("yearsOfExperience")}
            />
          </div>
        </div>

        {/* Primary & Secondary Job Types + Category-Scoped Skills */}
        <JobTypeSkillsSection
          groups={jobTypeGroups}
          categories={categories}
          disabled={!isProfileComplete || isSaving}
          onChange={setJobTypeGroups}
        />

        {/* Bio */}
        <div className="flex flex-col gap-1">
          <label className="text-xs font-semibold text-foreground">Bio</label>
          <Textarea
            rows={4}
            placeholder="Describe your services..."
            disabled={!isProfileComplete || isSaving}
            {...register("bio")}
          />
        </div>

        {/* Hourly Rates */}
        <div className="flex flex-col gap-2">
          <span className="text-xs font-semibold text-foreground">
            Hourly Rates
          </span>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <div className="flex flex-col gap-1">
              <label className="text-xs text-muted-foreground">
                Weekday ($/hr)
              </label>
              <Input
                type="number"
                min={0}
                step="0.01"
                placeholder="$0.00"
                disabled={!isProfileComplete || isSaving}
                {...register("ratePerHourWeekday")}
              />
            </div>
            <div className="flex flex-col gap-1">
              <label className="text-xs text-muted-foreground">
                Weekend ($/hr)
              </label>
              <Input
                type="number"
                min={0}
                step="0.01"
                placeholder="$0.00"
                disabled={!isProfileComplete || isSaving}
                {...register("ratePerHourWeekend")}
              />
            </div>
            <div className="flex flex-col gap-1">
              <label className="text-xs text-muted-foreground">
                Holiday ($/hr)
              </label>
              <Input
                type="number"
                min={0}
                step="0.01"
                placeholder="$0.00"
                disabled={!isProfileComplete || isSaving}
                {...register("ratePerHourHoliday")}
              />
            </div>
          </div>
        </div>

        {/* Subscription Rates */}
        <div className="flex flex-col gap-2">
          <span className="text-xs font-semibold text-foreground">
            Subscription Rates
          </span>
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <div className="flex flex-col gap-1">
              <label className="text-xs text-muted-foreground">
                1 Month ($)
              </label>
              <Input
                type="number"
                min={0}
                step="0.01"
                placeholder="$0.00"
                disabled={!isProfileComplete || isSaving}
                {...register("subscriptionRate1Month")}
              />
            </div>
            <div className="flex flex-col gap-1">
              <label className="text-xs text-muted-foreground">
                3 Months ($)
              </label>
              <Input
                type="number"
                min={0}
                step="0.01"
                placeholder="$0.00"
                disabled={!isProfileComplete || isSaving}
                {...register("subscriptionRate3Months")}
              />
            </div>
            <div className="flex flex-col gap-1">
              <label className="text-xs text-muted-foreground">
                6 Months ($)
              </label>
              <Input
                type="number"
                min={0}
                step="0.01"
                placeholder="$0.00"
                disabled={!isProfileComplete || isSaving}
                {...register("subscriptionRate6Months")}
              />
            </div>
          </div>
        </div>

        {/* Portfolio Attachments */}
        <div className="flex flex-col gap-2">
          <span className="text-xs font-semibold text-foreground">
            Portfolio Photos
          </span>
          <div className="flex flex-wrap items-center gap-2">
            {attachmentUrls.map((url, idx) => (
              <div
                key={url + idx}
                className="relative size-16 overflow-hidden rounded-lg border"
              >
                <img
                  src={url}
                  alt={`Portfolio ${idx + 1}`}
                  className="size-full object-cover"
                />
                <button
                  type="button"
                  onClick={() =>
                    setAttachmentUrls((prev) =>
                      prev.filter((_, i) => i !== idx),
                    )
                  }
                  aria-label="Remove attachment"
                  className="absolute top-0.5 right-0.5 rounded-full bg-background/80 p-0.5 text-foreground hover:bg-background"
                >
                  <X className="size-3" aria-hidden />
                </button>
              </div>
            ))}
            <label className="inline-flex h-16 cursor-pointer items-center gap-1.5 rounded-lg border border-dashed px-3 text-xs font-medium text-muted-foreground hover:bg-muted">
              {isUploading ? (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              ) : (
                <Upload className="size-4" aria-hidden />
              )}
              <span>Add Photos</span>
              <input
                type="file"
                multiple
                accept="image/*"
                className="sr-only"
                disabled={!isProfileComplete || isUploading}
                onChange={(e) => void handleUploadAttachments(e)}
              />
            </label>
          </div>
        </div>

        {feedback && (
          <SettingsAlert type={feedback.type} message={feedback.message} />
        )}

        <div>
          <Button type="submit" disabled={!isProfileComplete || isSaving}>
            {isSaving && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            {details?.exists ? "Update Details" : "Save Details"}
          </Button>
        </div>
      </form>
    </SettingsCard>
  );
}
