import { UserStatusBadge } from "@/components/admin-users/user-status-badge";
import type { T_verification_step } from "@/types/admin";
import { VerificationDocument } from "./verification-document";
import { rejectionReasonLabel, stepTitle } from "./verification-labels";
import { VerificationStepActions } from "./verification-step-actions";
import { VerificationStepFields } from "./verification-step-fields";

type VerificationStepCardProps = {
  step: T_verification_step;
  providerId: string;
};

/** One verification step: details, documents, and review actions or outcome. */
export function VerificationStepCard({
  step,
  providerId,
}: VerificationStepCardProps) {
  const isSubmitted = step.status === "submitted";

  return (
    <section
      aria-labelledby={`step-${step.id}`}
      className="space-y-4 rounded-xl border bg-card p-4 shadow-xs sm:p-6"
    >
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h2
          id={`step-${step.id}`}
          className="text-base font-semibold text-foreground"
        >
          {stepTitle(step.stepType)}
        </h2>
        {!isSubmitted && step.status && (
          <UserStatusBadge status={step.status} />
        )}
      </div>

      <VerificationStepFields step={step} />

      {step.files.length > 0 && (
        <ul className="space-y-2">
          {step.files.map((file, index) => (
            <VerificationDocument
              key={`${file.fileUrl}-${index}`}
              file={file}
            />
          ))}
        </ul>
      )}

      {isSubmitted && (
        <VerificationStepActions stepId={step.id} providerId={providerId} />
      )}

      {step.rejectionReason && (
        <p className="rounded-lg bg-destructive/10 px-3 py-2 text-sm text-destructive">
          <span className="font-semibold">Rejection Reason:</span>{" "}
          {rejectionReasonLabel(step.rejectionReason)}
          {step.rejectionNote && ` — ${step.rejectionNote}`}
        </p>
      )}
    </section>
  );
}
