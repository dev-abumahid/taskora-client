import { cn } from "@/lib/utils";

type SectionContainerProps = React.ComponentProps<"section"> & {
  /** Classes for the inner 1200px-wide content column. */
  innerClassName?: string;
};

/** Full-width landing section with the shared padding and max content width. */
export function SectionContainer({
  className,
  innerClassName,
  children,
  ...props
}: SectionContainerProps) {
  return (
    <section
      className={cn("px-4 py-12 sm:px-6 lg:px-12 lg:py-20", className)}
      {...props}
    >
      <div className={cn("mx-auto w-full max-w-300", innerClassName)}>
        {children}
      </div>
    </section>
  );
}
