import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useCreateSelfieSessionMutation,
  useGetVerificationCaseQuery,
  useSubmitVerificationBusinessMutation,
  useSubmitVerificationIdentityMutation,
  useSubmitVerificationPoliceCheckMutation,
  useSubmitVerificationRightToWorkMutation,
} from "@/redux/apis/provider-settings.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import type { T_verification_step } from "@/types/provider-settings";
import { cn } from "cn";
import {
  Camera,
  CheckCircle2,
  ExternalLink,
  Info,
  LoaderCircle,
  Upload,
} from "lucide-react";
import { useState, type ChangeEvent, type ReactNode } from "react";
import { SettingsAlert, SettingsCard } from "./settings-card";

/** Two-column Verification tab with all 5 verification steps. */
export function VerificationTab() {
  const { data: verificationCase, isLoading } = useGetVerificationCaseQuery();

  if (isLoading) {
    return (
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2" aria-busy="true">
        <Skeleton className="h-56 rounded-xl" />
        <Skeleton className="h-56 rounded-xl" />
        <Skeleton className="h-56 rounded-xl" />
        <Skeleton className="h-56 rounded-xl" />
      </div>
    );
  }

  const steps = verificationCase?.steps ?? [];
  const stepOf = (type: string) =>
    steps.find((s) => s.stepType.toUpperCase() === type.toUpperCase());
  const isApproved = verificationCase?.status === "approved";

  return (
    <div className="flex flex-col gap-6">
      <div
        className={cn(
          "flex items-center gap-3 rounded-xl border px-4 py-3 text-sm",
          isApproved
            ? "border-success/40 bg-success/10 text-success"
            : "border-warning/40 bg-warning/10 text-warning",
        )}
      >
        {isApproved ? (
          <CheckCircle2 className="size-5 shrink-0" aria-hidden />
        ) : (
          <Info className="size-5 shrink-0" aria-hidden />
        )}
        <span>
          {isApproved
            ? "Your account is verified and approved."
            : "Verification is pending or not approved. You need to upload both ABN and Driving License to get your business approved."}
        </span>
      </div>

      <div className="grid grid-cols-1 items-start gap-6 lg:grid-cols-2">
        <BusinessStepCard step={stepOf("BUSINESS")} />
        <IdentityStepCard step={stepOf("IDENTITY")} />
        <SelfieStepCard step={stepOf("SELFIE")} />
        <RightToWorkStepCard step={stepOf("RIGHT_TO_WORK")} />
        <PoliceCheckStepCard step={stepOf("POLICE_CHECK")} />
      </div>
    </div>
  );
}

function StepCardShell({
  stepLabel,
  title,
  step,
  children,
}: {
  stepLabel: string;
  title: string;
  step?: T_verification_step;
  children: ReactNode;
}) {
  const status = step?.status ?? "pending";
  const isSubmitted = step?.isSubmitted ?? false;

  let badgeLabel = "Pending";
  let badgeClass = "bg-warning/15 text-warning";
  if (status === "approved") {
    badgeLabel = "Approved";
    badgeClass = "bg-success/15 text-success";
  } else if (status === "rejected") {
    badgeLabel = "Rejected";
    badgeClass = "bg-destructive/15 text-destructive";
  } else if (isSubmitted) {
    badgeLabel = "Submitted";
    badgeClass = "bg-accent text-primary";
  }

  return (
    <SettingsCard
      title={`${stepLabel}: ${title}`}
      action={
        <span
          className={cn(
            "shrink-0 rounded-full px-2.5 py-0.5 text-xs font-semibold",
            badgeClass,
          )}
        >
          {badgeLabel}
        </span>
      }
    >
      <div className="flex flex-col gap-4">
        {status === "rejected" && (step?.rejectionReason || step?.rejectionNote) && (
          <SettingsAlert
            type="error"
            message={
              [step.rejectionReason, step.rejectionNote]
                .filter(Boolean)
                .join(" — ") || "This step was rejected. Please resubmit."
            }
          />
        )}
        {children}
      </div>
    </SettingsCard>
  );
}

function FileUploadField({
  label,
  url,
  disabled,
  onUploaded,
}: {
  label: string;
  url?: string;
  disabled: boolean;
  onUploaded: (url: string) => void;
}) {
  const [uploadFiles, { isLoading }] = useUploadFilesMutation();
  const [error, setError] = useState<string | null>(null);

  const handleFile = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setError(null);
    try {
      const res = await uploadFiles({
        files: [file],
        folder: "verification",
      }).unwrap();
      if (res[0]?.url) onUploaded(res[0].url);
    } catch (err) {
      setError(
        getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Upload failed.",
        ),
      );
    }
  };

  return (
    <div className="flex flex-col gap-1.5">
      <span className="text-xs font-semibold text-foreground">{label}</span>
      <div className="flex flex-wrap items-center gap-2">
        <label className="inline-flex cursor-pointer items-center gap-2 rounded-lg border px-3 py-2 text-xs font-medium text-foreground transition-colors hover:bg-muted">
          {isLoading ? (
            <LoaderCircle className="size-4 animate-spin" aria-hidden />
          ) : (
            <Upload className="size-4" aria-hidden />
          )}
          <span>{url ? "Replace File" : "Upload File"}</span>
          <input
            type="file"
            accept="image/*,.pdf"
            className="sr-only"
            disabled={disabled || isLoading}
            onChange={(e) => void handleFile(e)}
          />
        </label>
        {url && (
          <a
            href={url}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1 text-xs font-medium text-primary hover:underline"
          >
            <span>View uploaded</span>
            <ExternalLink className="size-3" aria-hidden />
          </a>
        )}
      </div>
      {error && <span className="text-xs text-destructive">{error}</span>}
    </div>
  );
}

function BusinessStepCard({ step }: { step?: T_verification_step }) {
  const [abn, setAbn] = useState(step?.abn ?? "");
  const [fileUrl, setFileUrl] = useState(step?.file?.fileUrl ?? "");
  const [submitBusiness, { isLoading }] =
    useSubmitVerificationBusinessMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const isLocked = step?.status === "approved";

  const handleSubmit = async () => {
    setFeedback(null);
    if (!abn.trim()) {
      setFeedback({ type: "error", message: "ABN is required." });
      return;
    }
    try {
      await submitBusiness({
        abn: abn.trim(),
        ...(fileUrl ? { fileUrl } : {}),
      }).unwrap();
      setFeedback({ type: "success", message: "Business details submitted." });
    } catch (err) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit business details.",
        ),
      });
    }
  };

  return (
    <StepCardShell stepLabel="Step 1" title="Business Details" step={step}>
      <div className="flex flex-col gap-1.5">
        <label className="text-xs font-semibold text-foreground">
          ABN <span className="text-destructive">*</span>
        </label>
        <Input
          value={abn}
          onChange={(e) => setAbn(e.target.value)}
          placeholder="Enter 11-digit ABN"
          disabled={isLocked || isLoading}
        />
      </div>

      <FileUploadField
        label="ABN Registration Document"
        url={fileUrl}
        disabled={isLocked || isLoading}
        onUploaded={setFileUrl}
      />

      {feedback && (
        <SettingsAlert type={feedback.type} message={feedback.message} />
      )}

      {!isLocked && (
        <div>
          <Button
            type="button"
            size="sm"
            disabled={isLoading}
            onClick={() => void handleSubmit()}
          >
            {isLoading && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            Submit Business Details
          </Button>
        </div>
      )}
    </StepCardShell>
  );
}

function IdentityStepCard({ step }: { step?: T_verification_step }) {
  const [identityType, setIdentityType] = useState(
    step?.identityType ?? "DRIVING_LICENSE",
  );
  const [frontUrl, setFrontUrl] = useState(
    step?.file?.frontUrl ?? step?.file?.fileUrl ?? "",
  );
  const [backUrl, setBackUrl] = useState(step?.file?.backUrl ?? "");
  const [submitIdentity, { isLoading }] =
    useSubmitVerificationIdentityMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const isLocked = step?.status === "approved";

  const handleSubmit = async () => {
    setFeedback(null);
    if (!frontUrl) {
      setFeedback({ type: "error", message: "Front document is required." });
      return;
    }
    try {
      await submitIdentity({
        identityType,
        frontUrl,
        ...(backUrl ? { backUrl } : {}),
      }).unwrap();
      setFeedback({
        type: "success",
        message: "Identity verification submitted.",
      });
    } catch (err) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit identity verification.",
        ),
      });
    }
  };

  return (
    <StepCardShell stepLabel="Step 2" title="Identity Verification" step={step}>
      <div className="flex flex-col gap-1.5">
        <label className="text-xs font-semibold text-foreground">
          Document Type
        </label>
        <select
          value={identityType}
          onChange={(e) => setIdentityType(e.target.value)}
          disabled={isLocked || isLoading}
          className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
        >
          <option value="DRIVING_LICENSE">Driving License</option>
          <option value="PASSPORT">Passport</option>
        </select>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <FileUploadField
          label="Front Side *"
          url={frontUrl}
          disabled={isLocked || isLoading}
          onUploaded={setFrontUrl}
        />
        <FileUploadField
          label="Back Side (if applicable)"
          url={backUrl}
          disabled={isLocked || isLoading}
          onUploaded={setBackUrl}
        />
      </div>

      {feedback && (
        <SettingsAlert type={feedback.type} message={feedback.message} />
      )}

      {!isLocked && (
        <div>
          <Button
            type="button"
            size="sm"
            disabled={isLoading}
            onClick={() => void handleSubmit()}
          >
            {isLoading && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            Submit Identity
          </Button>
        </div>
      )}
    </StepCardShell>
  );
}

function SelfieStepCard({ step }: { step?: T_verification_step }) {
  const [createSession, { isLoading }] = useCreateSelfieSessionMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const isLocked = step?.status === "approved";

  const handleStartSelfie = async () => {
    setFeedback(null);
    try {
      const { sessionUrl } = await createSession().unwrap();
      if (sessionUrl) {
        window.open(sessionUrl, "_blank", "noopener,noreferrer");
        setFeedback({
          type: "success",
          message: "Selfie verification session opened in a new tab.",
        });
      } else {
        setFeedback({
          type: "error",
          message: "Could not obtain verification session URL.",
        });
      }
    } catch (err) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to start selfie session.",
        ),
      });
    }
  };

  return (
    <StepCardShell stepLabel="Step 3" title="Real-Time Selfie" step={step}>
      <p className="text-xs leading-relaxed text-muted-foreground">
        Complete a quick real-time selfie check to verify your identity matches
        your submitted photo ID.
      </p>

      {feedback && (
        <SettingsAlert type={feedback.type} message={feedback.message} />
      )}

      {!isLocked && (
        <div>
          <Button
            type="button"
            size="sm"
            disabled={isLoading}
            onClick={() => void handleStartSelfie()}
          >
            {isLoading ? (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            ) : (
              <Camera className="size-4" aria-hidden />
            )}
            Start Selfie Verification
          </Button>
        </div>
      )}
    </StepCardShell>
  );
}

function RightToWorkStepCard({ step }: { step?: T_verification_step }) {
  const [status, setStatus] = useState(
    step?.rightToWorkStatus ?? "AUSTRALIAN_CITIZEN",
  );
  const [citizenDocType, setCitizenDocType] = useState(
    step?.citizenDocumentType ?? "PASSPORT",
  );
  const [fileUrl, setFileUrl] = useState(step?.file?.fileUrl ?? "");
  const [passportFileUrl, setPassportFileUrl] = useState(
    step?.file?.passportFileUrl ?? "",
  );
  const [vevoFileUrl, setVevoFileUrl] = useState(step?.file?.vevoFileUrl ?? "");
  const [submitRtw, { isLoading }] = useSubmitVerificationRightToWorkMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const isLocked = step?.status === "approved";

  const handleSubmit = async () => {
    setFeedback(null);
    try {
      await submitRtw({
        rightToWorkStatus: status,
        ...(status === "AUSTRALIAN_CITIZEN"
          ? { citizenDocumentType: citizenDocType, fileUrl: fileUrl || undefined }
          : {
              passportFileUrl: passportFileUrl || undefined,
              vevoFileUrl: vevoFileUrl || undefined,
            }),
      }).unwrap();
      setFeedback({
        type: "success",
        message: "Right to work documents submitted.",
      });
    } catch (err) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit right to work.",
        ),
      });
    }
  };

  return (
    <StepCardShell stepLabel="Step 4" title="Right to Work" step={step}>
      <div className="flex flex-col gap-1.5">
        <label className="text-xs font-semibold text-foreground">
          Residency / Visa Status
        </label>
        <select
          value={status}
          onChange={(e) => setStatus(e.target.value)}
          disabled={isLocked || isLoading}
          className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
        >
          <option value="AUSTRALIAN_CITIZEN">Australian Citizen</option>
          <option value="PERMANENT_RESIDENT">Permanent Resident</option>
          <option value="WORK_VISA">Work Visa Holder</option>
        </select>
      </div>

      {status === "AUSTRALIAN_CITIZEN" ? (
        <div className="flex flex-col gap-3">
          <div className="flex flex-col gap-1.5">
            <label className="text-xs font-semibold text-foreground">
              Document Type
            </label>
            <select
              value={citizenDocType}
              onChange={(e) => setCitizenDocType(e.target.value)}
              disabled={isLocked || isLoading}
              className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none"
            >
              <option value="PASSPORT">Australian Passport</option>
              <option value="BIRTH_CERTIFICATE">Birth Certificate</option>
              <option value="CITIZENSHIP_CERTIFICATE">
                Citizenship Certificate
              </option>
            </select>
          </div>
          <FileUploadField
            label="Supporting Document"
            url={fileUrl}
            disabled={isLocked || isLoading}
            onUploaded={setFileUrl}
          />
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <FileUploadField
            label="Passport Document"
            url={passportFileUrl}
            disabled={isLocked || isLoading}
            onUploaded={setPassportFileUrl}
          />
          <FileUploadField
            label="VEVO Check Document"
            url={vevoFileUrl}
            disabled={isLocked || isLoading}
            onUploaded={setVevoFileUrl}
          />
        </div>
      )}

      {feedback && (
        <SettingsAlert type={feedback.type} message={feedback.message} />
      )}

      {!isLocked && (
        <div>
          <Button
            type="button"
            size="sm"
            disabled={isLoading}
            onClick={() => void handleSubmit()}
          >
            {isLoading && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            Submit Right to Work
          </Button>
        </div>
      )}
    </StepCardShell>
  );
}

function PoliceCheckStepCard({ step }: { step?: T_verification_step }) {
  const [policeRefNo, setPoliceRefNo] = useState(step?.policeRefNo ?? "");
  const [fileUrl, setFileUrl] = useState(step?.file?.fileUrl ?? "");
  const [submitPolice, { isLoading }] =
    useSubmitVerificationPoliceCheckMutation();
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const isLocked = step?.status === "approved";

  const handleSubmit = async () => {
    setFeedback(null);
    if (!policeRefNo.trim()) {
      setFeedback({
        type: "error",
        message: "Police reference number is required.",
      });
      return;
    }
    try {
      await submitPolice({
        policeRefNo: policeRefNo.trim(),
        ...(fileUrl ? { fileUrl } : {}),
      }).unwrap();
      setFeedback({ type: "success", message: "Police check submitted." });
    } catch (err) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          err as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit police check.",
        ),
      });
    }
  };

  return (
    <StepCardShell stepLabel="Step 5" title="Police Check" step={step}>
      <div className="flex flex-col gap-1.5">
        <label className="text-xs font-semibold text-foreground">
          Police Check Reference Number{" "}
          <span className="text-destructive">*</span>
        </label>
        <Input
          value={policeRefNo}
          onChange={(e) => setPoliceRefNo(e.target.value)}
          placeholder="Enter reference number"
          disabled={isLocked || isLoading}
        />
      </div>

      <FileUploadField
        label="Police Check Certificate"
        url={fileUrl}
        disabled={isLocked || isLoading}
        onUploaded={setFileUrl}
      />

      {feedback && (
        <SettingsAlert type={feedback.type} message={feedback.message} />
      )}

      {!isLocked && (
        <div>
          <Button
            type="button"
            size="sm"
            disabled={isLoading}
            onClick={() => void handleSubmit()}
          >
            {isLoading && (
              <LoaderCircle className="size-4 animate-spin" aria-hidden />
            )}
            Submit Police Check
          </Button>
        </div>
      )}
    </StepCardShell>
  );
}
