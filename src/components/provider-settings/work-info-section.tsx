import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetWorkInfoQuery,
  useSaveWorkInfoMutation,
} from "@/redux/apis/provider-settings.api";
import { LoaderCircle } from "lucide-react";
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form";
import { SettingsAlert, SettingsCard } from "./settings-card";

type WorkInfoFormValues = {
  businessName: string;
  abn: string;
  acn: string;
};

/** Business Name, ABN, and ACN section in the Profile tab. */
export function WorkInfoSection({
  isProfileComplete,
}: {
  isProfileComplete: boolean;
}) {
  const { data: workInfo, isLoading } = useGetWorkInfoQuery();
  const [saveWorkInfo, { isLoading: isSaving }] = useSaveWorkInfoMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<WorkInfoFormValues>({
    defaultValues: { businessName: "", abn: "", acn: "" },
  });

  useEffect(() => {
    if (!workInfo) return;
    reset({
      businessName: workInfo.businessName,
      abn: workInfo.abn,
      acn: workInfo.acn,
    });
  }, [workInfo, reset]);

  const onSubmit = async (values: WorkInfoFormValues) => {
    setFeedback(null);
    try {
      const message = await saveWorkInfo({
        isEdit: Boolean(workInfo?.exists),
        payload: {
          businessName: values.businessName.trim(),
          abn: values.abn.trim(),
          acn: values.acn.trim(),
        },
      }).unwrap();
      setFeedback({ type: "success", message });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to save work info.",
        ),
      });
    }
  };

  if (isLoading) {
    return (
      <SettingsCard title="Work Information">
        <div className="space-y-3" aria-busy="true">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      </SettingsCard>
    );
  }

  return (
    <SettingsCard
      title="Work Information"
      description="Required before adding bank account details."
    >
      <form
        noValidate
        onSubmit={handleSubmit(onSubmit)}
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <label className="text-xs font-semibold text-foreground">
            Business Name <span className="text-destructive">*</span>
          </label>
          <Input
            placeholder="Enter business name"
            disabled={!isProfileComplete || isSaving}
            {...register("businessName", {
              required: "Business name is required",
            })}
          />
          {errors.businessName && (
            <span className="text-xs text-destructive">
              {errors.businessName.message}
            </span>
          )}
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              ABN <span className="text-destructive">*</span>
            </label>
            <Input
              placeholder="11 digits"
              disabled={!isProfileComplete || isSaving}
              {...register("abn", { required: "ABN is required" })}
            />
            {errors.abn && (
              <span className="text-xs text-destructive">
                {errors.abn.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">ACN</label>
            <Input
              placeholder="9 digits (optional)"
              disabled={!isProfileComplete || isSaving}
              {...register("acn")}
            />
          </div>
        </div>

        {!isProfileComplete && (
          <p className="text-xs text-muted-foreground">
            Complete your Profile Information above to enable Work Info.
          </p>
        )}

        {feedback && (
          <SettingsAlert type={feedback.type} message={feedback.message} />
        )}

        <div>
          <Button type="submit" disabled={!isProfileComplete || isSaving}>
            {isSaving && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            {workInfo?.exists ? "Update Work Info" : "Save Work Info"}
          </Button>
        </div>
      </form>
    </SettingsCard>
  );
}
