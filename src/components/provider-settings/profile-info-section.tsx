import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useGetLocationStatesQuery,
  useGetLocationSuburbsQuery,
  useGetMyProfileQuery,
  useSaveMyProfileMutation,
} from "@/redux/apis/provider-settings.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import { useAppSelector } from "@/redux/hooks";
import { BadgeCheck, Camera, LoaderCircle } from "lucide-react";
import { useEffect, useState, type ChangeEvent } from "react";
import { useForm } from "react-hook-form";
import { PhoneOtpDialog } from "./phone-otp-dialog";
import { SettingsAlert, SettingsCard } from "./settings-card";

type ProfileFormValues = {
  firstName: string;
  lastName: string;
  phone: string;
  dateOfBirth: string;
  country: string;
  streetAddress: string;
  state: string;
  suburb: string;
  postcode: string;
};

/** Provider's basic personal & address details form. */
export function ProfileInfoSection() {
  const authEmail = useAppSelector((s) => s.auth.email);
  const { data: profile, isLoading } = useGetMyProfileQuery();
  const [saveProfile, { isLoading: isSaving }] = useSaveMyProfileMutation();
  const [uploadFiles, { isLoading: isUploading }] = useUploadFilesMutation();

  const [avatarUrl, setAvatarUrl] = useState("");
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const {
    register,
    handleSubmit,
    reset,
    watch,
    setValue,
    formState: { errors },
  } = useForm<ProfileFormValues>({
    defaultValues: {
      firstName: "",
      lastName: "",
      phone: "",
      dateOfBirth: "",
      country: "AU",
      streetAddress: "",
      state: "",
      suburb: "",
      postcode: "",
    },
  });

  const selectedState = watch("state");

  const { data: states = [] } = useGetLocationStatesQuery({ limit: 50 });
  const { data: suburbs = [] } = useGetLocationSuburbsQuery(
    { state: selectedState || undefined, limit: 100 },
    { skip: !selectedState },
  );

  useEffect(() => {
    if (!profile) return;
    setAvatarUrl(profile.avatarUrl);
    reset({
      firstName: profile.firstName,
      lastName: profile.lastName,
      phone: profile.phone,
      dateOfBirth: profile.dateOfBirth
        ? profile.dateOfBirth.slice(0, 10)
        : "",
      country: profile.country || "AU",
      streetAddress: profile.streetAddress,
      state: profile.state,
      suburb: profile.suburb,
      postcode: profile.postcode,
    });
  }, [profile, reset]);

  const handleAvatarChange = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setFeedback(null);
    try {
      const uploaded = await uploadFiles({
        files: [file],
        folder: "profile",
      }).unwrap();
      if (uploaded[0]?.url) {
        setAvatarUrl(uploaded[0].url);
      }
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to upload avatar.",
        ),
      });
    }
  };

  const onSubmit = async (values: ProfileFormValues) => {
    setFeedback(null);
    try {
      const message = await saveProfile({
        isEdit: Boolean(profile?.hasProfile),
        payload: {
          firstName: values.firstName.trim(),
          lastName: values.lastName.trim(),
          phone: values.phone.trim(),
          dateOfBirth: values.dateOfBirth || undefined,
          country: values.country.trim() || "AU",
          streetAddress: values.streetAddress.trim(),
          state: values.state.trim(),
          suburb: values.suburb.trim(),
          postcode: values.postcode.trim(),
          ...(avatarUrl ? { avatarUrl } : {}),
        },
      }).unwrap();
      setFeedback({ type: "success", message });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to save profile.",
        ),
      });
    }
  };

  if (isLoading) {
    return (
      <SettingsCard title="Profile Information">
        <div className="space-y-3" aria-busy="true">
          <Skeleton className="h-16 w-16 rounded-full" />
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      </SettingsCard>
    );
  }

  return (
    <SettingsCard
      title="Profile Information"
      description="Personal contact details and residential address."
    >
      <form
        noValidate
        onSubmit={handleSubmit(onSubmit)}
        className="flex flex-col gap-4"
      >
        <div className="flex items-center gap-4">
          <Avatar className="size-16 border">
            <AvatarImage src={avatarUrl || undefined} alt="Profile avatar" />
            <AvatarFallback className="bg-primary/10 font-semibold text-primary">
              {(profile?.firstName?.[0] ?? "P").toUpperCase()}
            </AvatarFallback>
          </Avatar>
          <label className="inline-flex cursor-pointer items-center gap-2 rounded-lg border px-3 py-2 text-xs font-medium text-foreground transition-colors hover:bg-muted">
            {isUploading ? (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            ) : (
              <Camera className="size-4" aria-hidden />
            )}
            <span>{isUploading ? "Uploading..." : "Change Photo"}</span>
            <input
              type="file"
              accept="image/*"
              className="sr-only"
              disabled={isUploading}
              onChange={(e) => void handleAvatarChange(e)}
            />
          </label>
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <Field label="First Name" required error={errors.firstName?.message}>
            <Input
              placeholder="First name"
              {...register("firstName", { required: "First name is required" })}
            />
          </Field>

          <Field label="Last Name" required error={errors.lastName?.message}>
            <Input
              placeholder="Last name"
              {...register("lastName", { required: "Last name is required" })}
            />
          </Field>

          <Field label="Email">
            <Input value={profile?.email || authEmail || ""} disabled />
          </Field>

          <Field label="Phone" required error={errors.phone?.message}>
            <div className="flex gap-2">
              <Input
                placeholder="+61 400 000 000"
                className="min-w-0 flex-1"
                {...register("phone", { required: "Phone is required" })}
              />
              {profile?.phoneVerified ? (
                <span className="inline-flex shrink-0 items-center gap-1 rounded-md bg-success/10 px-2 text-xs font-semibold text-success">
                  <BadgeCheck className="size-4" aria-hidden />
                  Verified
                </span>
              ) : (
                profile?.phone && <PhoneOtpDialog />
              )}
            </div>
          </Field>

          <Field label="Date of Birth">
            <Input type="date" {...register("dateOfBirth")} />
          </Field>

          <Field label="Country" required error={errors.country?.message}>
            <Input
              placeholder="AU"
              {...register("country", { required: "Country is required" })}
            />
          </Field>
        </div>

        <Field
          label="Street Address"
          required
          error={errors.streetAddress?.message}
        >
          <Input
            placeholder="123 Example Street"
            {...register("streetAddress", {
              required: "Street address is required",
            })}
          />
        </Field>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <Field label="State" required error={errors.state?.message}>
            {states.length > 0 ? (
              <select
                className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
                value={selectedState}
                onChange={(e) => {
                  setValue("state", e.target.value, { shouldValidate: true });
                  setValue("suburb", "");
                }}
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
                placeholder="NSW"
                {...register("state", { required: "State is required" })}
              />
            )}
          </Field>

          <Field label="Suburb" required error={errors.suburb?.message}>
            {suburbs.length > 0 ? (
              <select
                className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
                {...register("suburb", { required: "Suburb is required" })}
              >
                <option value="">Select suburb</option>
                {suburbs.map((s) => (
                  <option key={s.id} value={s.label}>
                    {s.label}
                  </option>
                ))}
              </select>
            ) : (
              <Input
                placeholder="Suburb"
                {...register("suburb", { required: "Suburb is required" })}
              />
            )}
          </Field>

          <Field label="Postcode" required error={errors.postcode?.message}>
            <Input
              placeholder="2000"
              {...register("postcode", { required: "Postcode is required" })}
            />
          </Field>
        </div>

        {feedback && (
          <SettingsAlert type={feedback.type} message={feedback.message} />
        )}

        <div>
          <Button type="submit" disabled={isSaving}>
            {isSaving && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            {profile?.hasProfile ? "Update Profile" : "Save Profile"}
          </Button>
        </div>
      </form>
    </SettingsCard>
  );
}

function Field({
  label,
  required,
  error,
  children,
}: {
  label: string;
  required?: boolean;
  error?: string;
  children: React.ReactNode;
}) {
  return (
    <div className="flex flex-col gap-1.5">
      <label className="text-xs font-semibold text-foreground">
        {label}
        {required && <span className="text-destructive"> *</span>}
      </label>
      {children}
      {error && <span className="text-xs text-destructive">{error}</span>}
    </div>
  );
}
