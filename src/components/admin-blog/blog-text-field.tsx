import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import type { InputHTMLAttributes } from "react";
import { useFormContext, type RegisterOptions } from "react-hook-form";
import type { BlogFormValues } from "./blog-editor-values";

type TextFieldName = "title" | "shortDesc" | "readingTime" | "coverImage";

type BlogTextFieldProps = {
  name: TextFieldName;
  label: string;
  placeholder: string;
  /** Multi-line input. */
  multiline?: boolean;
  rules?: RegisterOptions<BlogFormValues, TextFieldName>;
  inputMode?: InputHTMLAttributes<HTMLInputElement>["inputMode"];
  type?: string;
  maxLength?: number;
};

const required = (value: unknown) =>
  (typeof value === "string" && Boolean(value.trim())) || "Required";

/** Labelled text input of the article editor, with its error. */
export function BlogTextField({
  name,
  label,
  placeholder,
  multiline,
  rules,
  inputMode,
  type = "text",
  maxLength,
}: BlogTextFieldProps) {
  const {
    register,
    formState: { errors },
  } = useFormContext<BlogFormValues>();
  const id = `blog-${name}`;
  const error = errors[name]?.message;
  const props = {
    id,
    placeholder,
    maxLength,
    "aria-invalid": Boolean(error),
    "aria-describedby": error ? `${id}-error` : undefined,
    ...register(name, { validate: required, ...rules }),
  };

  return (
    <div className="space-y-2">
      <label htmlFor={id} className="text-sm font-medium text-foreground">
        {label}
      </label>
      {multiline ? (
        <Textarea rows={2} className="resize-y" {...props} />
      ) : (
        <Input
          type={type}
          inputMode={inputMode}
          autoComplete="off"
          {...props}
        />
      )}
      {error && (
        <p id={`${id}-error`} className="text-xs text-destructive">
          {error}
        </p>
      )}
    </div>
  );
}
