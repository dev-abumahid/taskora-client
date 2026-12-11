import type { ReactNode } from "react";

type PostTaskFieldProps = {
  label: string;
  required?: boolean;
  /** id of the control, so the label focuses it. */
  htmlFor?: string;
  error?: string;
  children: ReactNode;
};

/** Label (with a red * when required), control and error message. */
export function PostTaskField({
  label,
  required = false,
  htmlFor,
  error,
  children,
}: PostTaskFieldProps) {
  const LabelTag = htmlFor ? "label" : "p";
  return (
    <div className="flex min-w-0 flex-col gap-2.5">
      <LabelTag
        htmlFor={htmlFor}
        className="text-sm font-semibold text-foreground"
      >
        {label}
        {required && (
          <span className="ml-1 font-bold text-destructive" aria-hidden>
            *
          </span>
        )}
      </LabelTag>
      {children}
      {error && (
        <p role="alert" className="text-xs text-destructive">
          {error}
        </p>
      )}
    </div>
  );
}
