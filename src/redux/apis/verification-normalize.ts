import type {
  T_verification_case,
  T_verification_file,
  T_verification_step,
} from "@/types/admin";

type Raw = Record<string, unknown>;

const text = (value: unknown) =>
  value == null || value === "" ? null : String(value);

/**
 * All documents of a step: `file`, each of `files`, and the passport / VEVO
 * URLs some steps carry inside `files` (same rule as the Flutter app).
 */
function stepFiles(raw: Raw): T_verification_file[] {
  const files: T_verification_file[] = [];
  const add = (fileUrl: unknown, label: unknown) => {
    if (typeof fileUrl === "string" && fileUrl) {
      files.push({ fileUrl, label: text(label) });
    }
  };
  const single = raw.file as Raw | null | undefined;
  if (single) add(single.fileUrl, single.label);
  for (const file of (raw.files as Raw[] | null | undefined) ?? []) {
    add(file.fileUrl, file.label);
    add(file.passportFileUrl, "Passport");
    add(file.vevoFileUrl, "VEVO Check");
  }
  return files;
}

function toStep(raw: Raw): T_verification_step {
  return {
    id: String(raw.id ?? ""),
    stepType: String(raw.stepType ?? ""),
    status: String(raw.status ?? ""),
    abn: text(raw.abn),
    identityType: text(raw.identityType),
    idNumber: text(raw.idNumber),
    rightToWorkStatus: text(raw.rightToWorkStatus),
    policeRefNo: text(raw.policeRefNo),
    citizenDocumentType: text(raw.citizenDocumentType),
    rejectionReason: text(raw.rejectionReason),
    rejectionNote: text(raw.rejectionNote),
    files: stepFiles(raw),
  };
}

/** The case may come wrapped in `data` or bare. */
export function toVerificationCase(response: Raw): T_verification_case {
  const raw = (response.data as Raw | undefined) ?? response;
  return {
    status: String(raw.status ?? ""),
    steps: ((raw.steps as Raw[] | undefined) ?? []).map(toStep),
  };
}
