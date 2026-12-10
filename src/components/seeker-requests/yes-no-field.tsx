import type { UseFormRegisterReturn } from "react-hook-form";

type YesNoFieldProps = {
  legend: string;
  registration: UseFormRegisterReturn;
};

const OPTIONS = [
  { value: "yes", label: "Yes" },
  { value: "no", label: "No" },
] as const;

/** A Yes / No question as a pair of radio buttons. */
export function YesNoField({ legend, registration }: YesNoFieldProps) {
  return (
    <fieldset className="flex flex-col gap-2">
      <legend className="mb-2 text-sm font-medium text-foreground">
        {legend}
      </legend>
      <div className="flex gap-6">
        {OPTIONS.map((option) => (
          <label
            key={option.value}
            className="flex cursor-pointer items-center gap-2 text-sm text-foreground"
          >
            <input
              type="radio"
              value={option.value}
              className="size-4 accent-primary"
              {...registration}
            />
            {option.label}
          </label>
        ))}
      </div>
    </fieldset>
  );
}
