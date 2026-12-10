import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { ImagePlus, X } from "lucide-react";
import { useEffect, useId, useMemo, useState, type ChangeEvent } from "react";

/** Files over this size are skipped (same 10 MB limit as Flutter). */
export const MAX_IMAGE_BYTES = 10 * 1024 * 1024;

/** The upload endpoint takes at most 10 files per request. */
export const MAX_IMAGES = 10;

type ImagePickerFieldProps = {
  label: string;
  /** Images already uploaded (kept unless removed). */
  urls?: string[];
  files: File[];
  onFilesChange: (files: File[]) => void;
  onUrlsChange?: (urls: string[]) => void;
};

function useObjectUrls(files: File[]) {
  const urls = useMemo(
    () => files.map((file) => URL.createObjectURL(file)),
    [files],
  );
  useEffect(
    () => () => urls.forEach((url) => URL.revokeObjectURL(url)),
    [urls],
  );
  return urls;
}

function Thumbnail({
  src,
  alt,
  onRemove,
}: {
  src: string;
  alt: string;
  onRemove: () => void;
}) {
  return (
    <li className="relative size-20 shrink-0 overflow-hidden rounded-lg border">
      <ImageWithFallback
        src={src}
        alt={alt}
        className="size-full object-cover"
      />
      <button
        type="button"
        onClick={onRemove}
        aria-label={`Remove ${alt}`}
        className="absolute top-1 right-1 flex size-6 items-center justify-center rounded-full bg-foreground/70 text-background outline-none focus-visible:ring-2 focus-visible:ring-ring"
      >
        <X className="size-3.5" aria-hidden />
      </button>
    </li>
  );
}

/** Pick images (max 10 MB each) and preview them, with already-uploaded ones first. */
export function ImagePickerField({
  label,
  urls = [],
  files,
  onFilesChange,
  onUrlsChange,
}: ImagePickerFieldProps) {
  const inputId = useId();
  const previews = useObjectUrls(files);
  const [skipped, setSkipped] = useState(0);
  const room = MAX_IMAGES - urls.length - files.length;

  const onPick = (event: ChangeEvent<HTMLInputElement>) => {
    const picked = Array.from(event.target.files ?? []);
    event.target.value = "";
    const valid = picked.filter((file) => file.size <= MAX_IMAGE_BYTES);
    setSkipped(picked.length - valid.length);
    if (valid.length > 0) onFilesChange([...files, ...valid.slice(0, room)]);
  };

  return (
    <div className="flex flex-col gap-2">
      <span className="text-sm font-medium text-foreground">{label}</span>
      <label
        htmlFor={inputId}
        className="flex cursor-pointer flex-col items-center justify-center gap-1 rounded-xl border border-dashed bg-muted/50 px-4 py-5 text-center text-sm text-muted-foreground transition-colors hover:bg-muted has-disabled:cursor-not-allowed has-disabled:opacity-60"
      >
        <ImagePlus className="size-7" aria-hidden />
        <span className="text-foreground">
          Add photos or{" "}
          <span className="font-semibold text-primary">browse</span>
        </span>
        <span className="text-xs">
          Up to {MAX_IMAGES} images, max 10 MB each
        </span>
        <input
          id={inputId}
          type="file"
          accept="image/*"
          multiple
          disabled={room <= 0}
          onChange={onPick}
          className="sr-only"
        />
      </label>
      {skipped > 0 && (
        <p role="alert" className="text-xs text-destructive">
          {skipped} file{skipped > 1 ? "s were" : " was"} skipped for being over
          10 MB.
        </p>
      )}
      {(urls.length > 0 || files.length > 0) && (
        <ul className="flex gap-2 overflow-x-auto pb-1">
          {urls.map((url, index) => (
            <Thumbnail
              key={url + index}
              src={url}
              alt={`photo ${index + 1}`}
              onRemove={() =>
                onUrlsChange?.(urls.filter((_, other) => other !== index))
              }
            />
          ))}
          {previews.map((url, index) => (
            <Thumbnail
              key={url}
              src={url}
              alt={files[index]?.name ?? `new photo ${index + 1}`}
              onRemove={() =>
                onFilesChange(files.filter((_, other) => other !== index))
              }
            />
          ))}
        </ul>
      )}
    </div>
  );
}
