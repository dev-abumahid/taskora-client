import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useSendContactMessageMutation } from "@/redux/apis/contact.api";
import { ArrowRight, CircleAlert, CircleCheck, Loader2 } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";

type ContactFormValues = {
  name: string;
  email: string;
  message: string;
};

function FieldLabel({
  htmlFor,
  label,
  required = false,
}: {
  htmlFor: string;
  label: string;
  required?: boolean;
}) {
  return (
    <label
      htmlFor={htmlFor}
      className="text-sm font-medium text-foreground"
    >
      {label}
      {required && <span className="text-destructive"> *</span>}
    </label>
  );
}

export function ContactForm() {
  const [sendContactMessage, { isLoading }] = useSendContactMessageMutation();
  const [submitted, setSubmitted] = useState(false);

  const {
    register,
    handleSubmit,
    reset,
    setError,
    formState: { errors },
  } = useForm<ContactFormValues>({
    defaultValues: { name: "", email: "", message: "" },
  });

  const onSubmit = async (values: ContactFormValues) => {
    setSubmitted(false);
    try {
      await sendContactMessage({
        name: values.name.trim(),
        email: values.email.trim(),
        message: values.message.trim(),
      }).unwrap();
      reset();
      setSubmitted(true);
    } catch (error) {
      setError("root", {
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to send message. Please try again.",
        ),
      });
    }
  };

  return (
    <form
      noValidate
      onSubmit={handleSubmit(onSubmit)}
      className="flex flex-1 flex-col gap-6"
    >
      <div className="flex flex-col gap-2">
        <FieldLabel htmlFor="contact-name" label="Your name" required />
        <Input
          id="contact-name"
          placeholder="Andrew"
          aria-invalid={!!errors.name}
          disabled={isLoading}
          className="h-12 rounded-xl px-4"
          {...register("name", {
            validate: (v) => v.trim() !== "" || "Required",
          })}
        />
        {errors.name && (
          <p className="text-xs font-medium text-destructive">
            {errors.name.message}
          </p>
        )}
      </div>

      <div className="flex flex-col gap-2">
        <FieldLabel htmlFor="contact-email" label="Email address" required />
        <Input
          id="contact-email"
          type="email"
          placeholder="you@gmail.com"
          aria-invalid={!!errors.email}
          disabled={isLoading}
          className="h-12 rounded-xl px-4"
          {...register("email", {
            validate: (v) => v.includes("@") || "Enter a valid email",
          })}
        />
        {errors.email && (
          <p className="text-xs font-medium text-destructive">
            {errors.email.message}
          </p>
        )}
      </div>

      <div className="flex flex-col gap-2">
        <FieldLabel htmlFor="contact-message" label="Your Message" />
        <Textarea
          id="contact-message"
          rows={5}
          disabled={isLoading}
          className="min-h-32 resize-y rounded-xl p-4"
          {...register("message")}
        />
      </div>

      {errors.root?.message && (
        <p
          role="alert"
          className="flex items-start gap-2 rounded-xl border border-destructive/30 bg-destructive/10 px-4 py-3 text-sm font-medium text-destructive"
        >
          <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
          {errors.root.message}
        </p>
      )}

      {submitted && (
        <p
          role="status"
          className="flex items-start gap-2 rounded-xl border border-success/30 bg-success/10 px-4 py-3 text-sm font-medium text-success"
        >
          <CircleCheck className="mt-0.5 size-4 shrink-0" aria-hidden />
          Message sent successfully! We will get back to you soon.
        </p>
      )}

      <Button
        type="submit"
        disabled={isLoading}
        className="mt-2 h-12 w-full rounded-xl text-sm font-semibold"
      >
        {isLoading ? (
          <>
            <Loader2 className="size-4 animate-spin" aria-hidden />
            Submitting...
          </>
        ) : (
          <>
            Submit
            <ArrowRight data-icon="inline-end" className="size-4" />
          </>
        )}
      </Button>
    </form>
  );
}
