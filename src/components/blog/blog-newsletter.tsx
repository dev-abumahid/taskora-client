import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { Mail } from "lucide-react";
import { useEffect } from "react";
import { useForm } from "react-hook-form";

type NewsletterValues = { email: string };

/**
 * "Stay Updated with Taskora" sign-up. There is no newsletter API yet, so,
 * like the Flutter app, it only confirms on screen.
 */
export function BlogNewsletter() {
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitSuccessful },
  } = useForm<NewsletterValues>({ defaultValues: { email: "" } });

  // Clear the field once a valid address is submitted, keeping the thank-you.
  useEffect(() => {
    if (isSubmitSuccessful) {
      reset({ email: "" }, { keepIsSubmitSuccessful: true });
    }
  }, [isSubmitSuccessful, reset]);

  const onSubmit = () => {};

  return (
    <section className="px-5 pt-11 pb-12 sm:px-6 lg:px-12 lg:pt-16 lg:pb-18">
      <div className="mx-auto flex max-w-300 flex-col gap-4.5 rounded-3xl bg-linear-to-br from-brand-deep to-brand-deep-end px-4.5 py-5.5 shadow-xl shadow-brand-deep/20 md:flex-row md:items-center md:gap-6 md:px-9 md:py-7.5">
        <div className="flex flex-1 items-start gap-4 md:items-center">
          <span className="flex size-12 shrink-0 items-center justify-center rounded-2xl bg-card text-primary md:size-15">
            <Mail className="size-6 md:size-7" aria-hidden />
          </span>
          <div className="flex flex-col gap-1">
            <h2 className="text-xl font-bold text-brand-deep-foreground md:text-2xl">
              Stay Updated with Taskora
            </h2>
            <p className="text-sm text-brand-deep-muted md:text-base">
              Get the latest tips, guides and platform updates straight to your
              inbox.
            </p>
          </div>
        </div>

        <form
          noValidate
          onSubmit={handleSubmit(onSubmit)}
          className="flex w-full flex-col gap-1.5 md:w-120"
        >
          <div
            className={cn(
              "flex h-13.5 items-center gap-2.5 rounded-full border bg-card py-1.25 pr-1.25 pl-5 md:h-14.5",
              errors.email && "border-destructive",
            )}
          >
            <Mail
              className="size-5 shrink-0 text-muted-foreground"
              aria-hidden
            />
            <label htmlFor="newsletter-email" className="sr-only">
              Email address
            </label>
            <input
              id="newsletter-email"
              type="email"
              autoComplete="email"
              placeholder="Enter your email address"
              aria-invalid={!!errors.email}
              aria-describedby="newsletter-status"
              className="min-w-0 flex-1 bg-transparent text-base text-foreground outline-none placeholder:text-muted-foreground"
              {...register("email", {
                required: "Please enter a valid email address.",
                pattern: {
                  value: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
                  message: "Please enter a valid email address.",
                },
              })}
            />
            <Button
              type="submit"
              className="h-11 shrink-0 rounded-full px-5 font-bold md:h-12 md:px-7.5"
            >
              Subscribe
            </Button>
          </div>
          <p
            id="newsletter-status"
            aria-live="polite"
            className="min-h-5 px-5 text-sm font-medium text-brand-deep-foreground"
          >
            {errors.email?.message ??
              (isSubmitSuccessful &&
                "Thank you for subscribing to Taskora Blog!")}
          </p>
        </form>
      </div>
    </section>
  );
}
