import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { getApiErrorMessage } from "@/lib/api-error";
import { useCreateSupportTicketMutation } from "@/redux/apis/support.api";
import { CircleAlert, Send } from "lucide-react";
import { useForm } from "react-hook-form";

type TicketValues = { subject: string; body: string };

const REQUIRED = "Please fill in all fields before submitting.";

/** Subject and message fields that create a support ticket. */
export function SupportTicketForm({
  onSubmitted,
}: {
  onSubmitted: () => void;
}) {
  const [createTicket, { isLoading }] = useCreateSupportTicketMutation();
  const {
    register,
    handleSubmit,
    setError,
    formState: { errors },
  } = useForm<TicketValues>({ defaultValues: { subject: "", body: "" } });

  const onSubmit = async ({ subject, body }: TicketValues) => {
    try {
      await createTicket({
        subject: subject.trim(),
        body: body.trim(),
        attachments: [],
      }).unwrap();
      onSubmitted();
    } catch (error) {
      setError("root", {
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to submit ticket. Please try again.",
        ),
      });
    }
  };

  const message =
    errors.root?.message ?? errors.subject?.message ?? errors.body?.message;
  const notBlank = (value: string) => value.trim() !== "" || REQUIRED;

  return (
    <form
      noValidate
      onSubmit={handleSubmit(onSubmit)}
      className="flex flex-col gap-3"
    >
      <label htmlFor="ticket-subject" className="sr-only">
        Subject
      </label>
      <Input
        id="ticket-subject"
        placeholder="Subject"
        maxLength={150}
        aria-invalid={!!errors.subject}
        disabled={isLoading}
        {...register("subject", { validate: notBlank })}
      />
      <label htmlFor="ticket-body" className="sr-only">
        Describe your issue
      </label>
      <Textarea
        id="ticket-body"
        rows={6}
        placeholder="Please describe your issue and what support you are looking for ..."
        aria-invalid={!!errors.body}
        disabled={isLoading}
        className="min-h-36 resize-y"
        {...register("body", { validate: notBlank })}
      />

      {message && (
        <p
          role="alert"
          className="flex items-start gap-2 text-sm font-medium text-destructive"
        >
          <CircleAlert className="mt-0.5 size-4 shrink-0" aria-hidden />
          {message}
        </p>
      )}

      <Button type="submit" disabled={isLoading} className="h-11 w-full">
        <Send data-icon="inline-start" />
        {isLoading ? "Submitting…" : "Submit Report"}
      </Button>
    </form>
  );
}
