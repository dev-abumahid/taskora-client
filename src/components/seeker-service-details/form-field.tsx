import type { ReactNode } from "react";

type FormFieldProps = {
  label: string;
  /** id of the control, so the label is tied to it; omit for groups. */
  htmlFor?: string;
  required?: boolean;
  error?: string;
  children: ReactNode;
};

/** Label, control and error message for one form field. */
export function FormField({
  label,
  htmlFor,
  required = false,
  error,
  children,
}: FormFieldProps) {
  const text = (
    <>
      {label}
      {required && <span className="text-destructive"> *</span>}
    </>
  );

  return (
    <div className="flex min-w-0 flex-col gap-2">
      {htmlFor ? (
        <label
          htmlFor={htmlFor}
          className="text-sm font-medium text-foreground"
        >
          {text}
        </label>
      ) : (
        <span className="text-sm font-medium text-foreground">{text}</span>
      )}
      {children}
      {error && (
        <p role="alert" className="text-xs text-destructive">
          {error}
        </p>
      )}
    </div>
  );
}
