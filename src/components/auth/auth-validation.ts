import type { RegisterOptions } from "react-hook-form";

/** Validation rules ported from old_flutter/lib/core/utils/validators.dart. */
export const EMAIL_PATTERN = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;

export const emailRules = {
  required: "Email is required",
  validate: (value: string) =>
    EMAIL_PATTERN.test(value.trim()) || "Enter a valid email address",
} satisfies RegisterOptions;

export function nameRules(field: string) {
  return {
    validate: (value: string) => {
      const name = value.trim();
      if (!name) return `${field} is required`;
      if (name.length < 2) return `${field} must be at least 2 characters`;
      if (!/^[a-zA-Z'-]+( [a-zA-Z'-]+)?$/.test(name)) {
        return `${field} can only contain letters, hyphens, apostrophes, and maximum one space`;
      }
      return true;
    },
  } satisfies RegisterOptions;
}

export function passwordFieldRules(field = "Password") {
  return {
    validate: (value: string) => {
      if (!value) return `${field} is required`;
      if (value.length < 8) return `${field} must be at least 8 characters`;
      if (!/[A-Za-z]/.test(value)) {
        return `${field} must contain at least one letter`;
      }
      if (!/[0-9]/.test(value))
        return `${field} must contain at least one number`;
      if (!/[!@#$%^&*(),.?":{}|<>]/.test(value)) {
        return `${field} must contain at least one special character`;
      }
      return true;
    },
  } satisfies RegisterOptions;
}

export const passwordRules = passwordFieldRules();
