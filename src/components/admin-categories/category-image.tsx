import { BlobImage } from "@/components/shared/blob-image";
import { LayoutGrid } from "lucide-react";

type CategoryImageProps = {
  url?: string;
  alt?: string;
  className?: string;
  /** Size of the placeholder icon. */
  iconClassName?: string;
};

/** A category icon / banner / cover, with a placeholder when missing. */
export function CategoryImage({
  url,
  alt,
  className,
  iconClassName = "size-4",
}: CategoryImageProps) {
  return (
    <BlobImage
      url={url}
      alt={alt}
      className={className}
      fallback={<LayoutGrid className={iconClassName} aria-hidden />}
    />
  );
}
