import type { T_verification_step } from "@/types/admin";

/** ABN, ID number, right to work and document type, when the step has them. */
export function VerificationStepFields({
  step,
}: {
  step: T_verification_step;
}) {
  const fields = [
    step.abn && { label: "ABN", value: step.abn },
    step.idNumber && {
      label: "ID",
      value: step.identityType
        ? `${step.idNumber} (${step.identityType})`
        : step.idNumber,
    },
    step.rightToWorkStatus && {
      label: "Right to Work",
      value: step.rightToWorkStatus,
    },
    step.citizenDocumentType && {
      label: "Document Type",
      value: step.citizenDocumentType,
    },
  ].filter((field): field is { label: string; value: string } =>
    Boolean(field),
  );

  if (fields.length === 0) return null;

  return (
    <dl className="grid gap-x-6 gap-y-2 text-sm sm:grid-cols-2">
      {fields.map((field) => (
        <div key={field.label} className="flex flex-wrap gap-1">
          <dt className="text-muted-foreground">{field.label}:</dt>
          <dd className="font-medium break-all text-foreground">
            {field.value}
          </dd>
        </div>
      ))}
    </dl>
  );
}
