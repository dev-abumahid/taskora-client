import { cn } from "@/lib/utils";
import { ImageOff } from "lucide-react";
import { useState, type ReactNode } from "react";

type ImageWithFallbackProps = React.ComponentProps<"img"> & {
  /** Rendered instead of the image when `src` is empty or fails to load. */
  fallback?: ReactNode;
};

export function ImageWithFallback({
  src,
  alt = "",
  className,
  fallback,
  ...props
}: ImageWithFallbackProps) {
  const [failedSrc, setFailedSrc] = useState<string | undefined>();

  if (!src || failedSrc === src) {
    return (
      <div
        role={alt ? "img" : undefined}
        aria-label={alt || undefined}
        className={cn(
          "flex items-center justify-center bg-accent text-primary",
          className,
        )}
      >
        {fallback ?? <ImageOff className="size-6" />}
      </div>
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      loading="lazy"
      onError={() => setFailedSrc(src)}
      className={className}
      {...props}
    />
  );
}
