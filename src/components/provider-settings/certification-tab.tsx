import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useCreateCertificationMutation,
  useGetCertificationsQuery,
  useGetLocationStatesQuery,
  useUpdateCertificationMutation,
} from "@/redux/apis/provider-settings.api";
import type { T_certification } from "@/types/provider-settings";
import { LoaderCircle, Plus } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { SettingsAlert, SettingsCard } from "./settings-card";

const LICENSE_TYPES = ["Professional", "Trade", "Business"];

type CertificationFormValues = {
  name: string;
  licenseNumber: string;
  licenseType: string;
  state: string;
  postcode: string;
};

/** Two-column Certifications tab for viewing, editing, and adding provider certifications. */
export function CertificationTab() {
  const { data: certifications = [], isLoading } = useGetCertificationsQuery();
  const [newFormIds, setNewFormIds] = useState<number[]>([]);

  if (isLoading) {
    return (
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2" aria-busy="true">
        <Skeleton className="h-72 rounded-xl" />
        <Skeleton className="h-72 rounded-xl" />
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="text-lg font-semibold text-foreground">
            Certifications & Licenses
          </h2>
          <p className="text-sm text-muted-foreground">
            Add your trade, business, or professional certifications.
          </p>
        </div>
        <Button
          type="button"
          variant="outline"
          onClick={() => setNewFormIds((prev) => [...prev, Date.now()])}
        >
          <Plus className="size-4" aria-hidden />
          Add Another
        </Button>
      </div>

      {certifications.length === 0 && newFormIds.length === 0 ? (
        <div className="flex min-h-48 flex-col items-center justify-center gap-3 rounded-xl border bg-card p-8 text-center">
          <p className="text-sm text-muted-foreground">
            No certifications found.
          </p>
          <Button
            type="button"
            variant="outline"
            onClick={() => setNewFormIds([Date.now()])}
          >
            <Plus className="size-4" aria-hidden />
            Add Certification
          </Button>
        </div>
      ) : (
        <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
          {certifications.map((cert) => (
            <CertificationCard key={cert.id} certification={cert} />
          ))}
          {newFormIds.map((tempId) => (
            <CertificationCard
              key={tempId}
              onSaved={() =>
                setNewFormIds((prev) => prev.filter((id) => id !== tempId))
              }
              onCancel={() =>
                setNewFormIds((prev) => prev.filter((id) => id !== tempId))
              }
            />
          ))}
        </div>
      )}
    </div>
  );
}

function CertificationCard({
  certification,
  onSaved,
  onCancel,
}: {
  certification?: T_certification;
  onSaved?: () => void;
  onCancel?: () => void;
}) {
  const isEditMode = Boolean(certification);
  const { data: states = [] } = useGetLocationStatesQuery({ limit: 50 });
  const [createCert, { isLoading: isCreating }] =
    useCreateCertificationMutation();
  const [updateCert, { isLoading: isUpdating }] =
    useUpdateCertificationMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<CertificationFormValues>({
    defaultValues: {
      name: certification?.name ?? "",
      licenseNumber: certification?.licenseNumber ?? "",
      licenseType: certification?.licenseType ?? "",
      state: certification?.state ?? "",
      postcode: certification?.postcode ?? "",
    },
  });

  const isBusy = isCreating || isUpdating;

  const onSubmit = async (values: CertificationFormValues) => {
    setFeedback(null);
    const body = {
      name: values.name.trim(),
      licenseNumber: values.licenseNumber.trim(),
      licenseType: values.licenseType,
      state: values.state,
      postcode: values.postcode.trim(),
    };
    try {
      const message = isEditMode
        ? await updateCert({ id: certification!.id, body }).unwrap()
        : await createCert(body).unwrap();
      setFeedback({ type: "success", message });
      onSaved?.();
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to save certification.",
        ),
      });
    }
  };

  return (
    <SettingsCard
      title={
        certification?.name || "New Certification"
      }
      description={
        certification?.licenseNumber
          ? `License #${certification.licenseNumber}`
          : "Enter your license details."
      }
    >
      <form
        noValidate
        onSubmit={handleSubmit(onSubmit)}
        className="flex flex-col gap-4"
      >
        <div className="flex flex-col gap-1.5">
          <label className="text-xs font-semibold text-foreground">
            Certification / License Name{" "}
            <span className="text-destructive">*</span>
          </label>
          <Input
            placeholder="Enter name"
            disabled={isBusy}
            {...register("name", { required: "Name is required" })}
          />
          {errors.name && (
            <span className="text-xs text-destructive">
              {errors.name.message}
            </span>
          )}
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              License Number <span className="text-destructive">*</span>
            </label>
            <Input
              placeholder="Enter number"
              disabled={isBusy}
              {...register("licenseNumber", {
                required: "License number is required",
              })}
            />
            {errors.licenseNumber && (
              <span className="text-xs text-destructive">
                {errors.licenseNumber.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              License Type <span className="text-destructive">*</span>
            </label>
            <select
              disabled={isBusy}
              className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
              {...register("licenseType", {
                required: "License type is required",
              })}
            >
              <option value="">Select type</option>
              {LICENSE_TYPES.map((type) => (
                <option key={type} value={type}>
                  {type}
                </option>
              ))}
            </select>
            {errors.licenseType && (
              <span className="text-xs text-destructive">
                {errors.licenseType.message}
              </span>
            )}
          </div>
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              State <span className="text-destructive">*</span>
            </label>
            {states.length > 0 ? (
              <select
                disabled={isBusy}
                className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
                {...register("state", { required: "State is required" })}
              >
                <option value="">Select state</option>
                {states.map((s) => (
                  <option key={s.id} value={s.label}>
                    {s.label}
                  </option>
                ))}
              </select>
            ) : (
              <Input
                placeholder="Enter state"
                disabled={isBusy}
                {...register("state", { required: "State is required" })}
              />
            )}
            {errors.state && (
              <span className="text-xs text-destructive">
                {errors.state.message}
              </span>
            )}
          </div>

          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              Post Code <span className="text-destructive">*</span>
            </label>
            <Input
              placeholder="Enter code"
              disabled={isBusy}
              {...register("postcode", { required: "Post code is required" })}
            />
            {errors.postcode && (
              <span className="text-xs text-destructive">
                {errors.postcode.message}
              </span>
            )}
          </div>
        </div>

        {feedback && (
          <SettingsAlert type={feedback.type} message={feedback.message} />
        )}

        <div className="flex items-center gap-3">
          <Button type="submit" disabled={isBusy}>
            {isBusy && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            {isEditMode ? "Update" : "Save"}
          </Button>
          {!isEditMode && onCancel && (
            <Button
              type="button"
              variant="outline"
              disabled={isBusy}
              onClick={onCancel}
            >
              Cancel
            </Button>
          )}
        </div>
      </form>
    </SettingsCard>
  );
}
