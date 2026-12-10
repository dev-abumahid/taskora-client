import { BlobImage } from "@/components/shared/blob-image";
import { Button } from "@/components/ui/button";
import { useObjectUrl } from "@/hooks/use-object-url";
import { ImagePlus, ImageUp, Undo2 } from "lucide-react";
import { useRef, type ChangeEvent } from "react";
import { useFormContext, useWatch } from "react-hook-form";
import { BlogPanel } from "./blog-panel";
import { BlogTextField } from "./blog-text-field";
import { coverUrlError, type BlogFormValues } from "./blog-editor-values";

/**
 * Cover image: pick a file (uploaded on save) or enter a public URL.
 * `originalUrl` is the saved cover, which may be a signed link.
 */
export function BlogCoverField({ originalUrl }: { originalUrl?: string }) {
  const { control, setValue, clearErrors } = useFormContext<BlogFormValues>();
  const [coverFile, coverImage] = useWatch({
    control,
    name: ["coverFile", "coverImage"],
  });
  const fileUrl = useObjectUrl(coverFile);
  const inputRef = useRef<HTMLInputElement>(null);
  const previewUrl =
    fileUrl ||
    (coverUrlError(coverImage, originalUrl) === null ? coverImage : "");

  const pick = (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    event.target.value = "";
    if (!file) return;
    setValue("coverFile", file, { shouldDirty: true });
    clearErrors("coverImage");
  };

  return (
    <BlogPanel title="Cover image">
      <p className="text-xs text-muted-foreground">
        Choose a 1600 × 1000 px landscape image. Keep the subject near the
        centre so it stays in view when the blog card and article header crop
        the edges.
      </p>

      <input
        ref={inputRef}
        type="file"
        accept="image/*"
        className="sr-only"
        tabIndex={-1}
        aria-label="Choose cover image"
        onChange={pick}
      />

      {previewUrl ? (
        <div className="space-y-2">
          <BlobImage
            url={previewUrl}
            alt="Cover preview"
            className="aspect-[1.6] w-full rounded-lg border object-cover"
          />
          <div className="flex flex-wrap items-center gap-1">
            <Button
              type="button"
              variant="ghost"
              size="sm"
              onClick={() => inputRef.current?.click()}
            >
              <ImageUp aria-hidden />
              Change image
            </Button>
            {coverFile && (
              <Button
                type="button"
                variant="ghost"
                size="sm"
                onClick={() => setValue("coverFile", null)}
              >
                <Undo2 aria-hidden />
                Undo
              </Button>
            )}
          </div>
          {coverFile && (
            <p className="truncate text-xs text-muted-foreground">
              {coverFile.name}
            </p>
          )}
        </div>
      ) : (
        <button
          type="button"
          onClick={() => inputRef.current?.click()}
          className="flex aspect-[1.6] w-full flex-col items-center justify-center gap-2 rounded-lg border border-dashed text-sm font-medium text-muted-foreground transition-colors hover:bg-muted/50 hover:text-foreground focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none"
        >
          <ImagePlus className="size-7" aria-hidden />
          Choose image
        </button>
      )}

      {!coverFile && (
        <BlogTextField
          name="coverImage"
          label="Cover image URL"
          placeholder="https://"
          type="url"
          inputMode="url"
          rules={{
            validate: (value, values) =>
              values.coverFile
                ? true
                : (coverUrlError(String(value), originalUrl) ?? true),
          }}
        />
      )}
    </BlogPanel>
  );
}
