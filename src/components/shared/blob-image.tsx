import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { useGetReadUrlQuery } from "@/redux/apis/storage.api";
import type { ReactNode } from "react";

type BlobImageProps = {
  url?: string;
  alt?: string;
  className?: string;
  /** Shown when there is no URL or the image fails to load. */
  fallback?: ReactNode;
};

/** Private Azure blobs need a signed read URL; other URLs load directly. */
const needsReadUrl = (url: string) =>
  url.includes("blob.core.windows.net") && !/[?&](sv|sig)=/.test(url);

/** An image stored in Azure Blob Storage (or any public URL). */
export function BlobImage({
  url,
  alt = "",
  className,
  fallback,
}: BlobImageProps) {
  const signed = Boolean(url && needsReadUrl(url));
  const { data: readUrl, isLoading } = useGetReadUrlQuery(url ?? "", {
    skip: !signed,
  });
  const src = signed ? (isLoading ? undefined : readUrl) : url;

  return (
    <ImageWithFallback
      src={src}
      alt={alt}
      className={className}
      fallback={fallback}
    />
  );
}
