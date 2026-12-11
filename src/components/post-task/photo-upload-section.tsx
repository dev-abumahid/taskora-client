import { Loader2, UploadCloud } from "lucide-react";
import { useRef, useState, type DragEvent } from "react";
import { PhotoTile } from "./photo-tile";
import type { PostTaskPhoto } from "./post-task-options";

const MAX_FILE_BYTES = 50 * 1024 * 1024;

function readAsDataUrl(file: File) {
  return new Promise<string>((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(reader.result as string);
    reader.onerror = () => reject(reader.error ?? new Error("Read failed"));
    reader.readAsDataURL(file);
  });
}

type PhotoUploadSectionProps = {
  photos: PostTaskPhoto[];
  onChange: (photos: PostTaskPhoto[]) => void;
};

/** Drop zone / file browser plus thumbnails. Uploads happen on posting. */
export function PhotoUploadSection({
  photos,
  onChange,
}: PhotoUploadSectionProps) {
  const inputRef = useRef<HTMLInputElement>(null);
  const [isReading, setIsReading] = useState(false);
  const [isDragging, setIsDragging] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const addFiles = async (fileList: FileList | null) => {
    const files = Array.from(fileList ?? []).filter((file) =>
      file.type.startsWith("image/"),
    );
    if (files.length === 0) return;
    setError(null);
    setIsReading(true);
    try {
      const tooLarge = files.filter((file) => file.size > MAX_FILE_BYTES);
      const accepted = files.filter((file) => file.size <= MAX_FILE_BYTES);
      const added = await Promise.all(
        accepted.map(async (file) => ({
          fileUrl: "",
          fileName: file.name,
          previewUrl: await readAsDataUrl(file),
        })),
      );
      onChange([...photos, ...added]);
      if (tooLarge.length > 0) {
        setError(
          `${tooLarge.map((file) => file.name).join(", ")} exceeds 50 MB.`,
        );
      }
    } catch (readError) {
      setError(`Could not load photo: ${String(readError)}`);
    } finally {
      setIsReading(false);
    }
  };

  const onDrop = (event: DragEvent<HTMLButtonElement>) => {
    event.preventDefault();
    setIsDragging(false);
    void addFiles(event.dataTransfer.files);
  };

  return (
    <div className="flex flex-col gap-4">
      <button
        type="button"
        disabled={isReading}
        onClick={() => inputRef.current?.click()}
        onDragOver={(event) => {
          event.preventDefault();
          setIsDragging(true);
        }}
        onDragLeave={() => setIsDragging(false)}
        onDrop={onDrop}
        data-dragging={isDragging || undefined}
        className="flex w-full flex-col items-center justify-center gap-2 rounded-lg border border-border bg-background px-4 py-12 text-center transition-colors hover:border-primary/50 focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none data-dragging:border-primary data-dragging:bg-accent"
      >
        {isReading ? (
          <Loader2 className="size-7 animate-spin text-primary" aria-hidden />
        ) : (
          <>
            <UploadCloud
              className="size-12 text-muted-foreground/70"
              aria-hidden
            />
            <span className="text-sm text-muted-foreground">
              Drag your file or{" "}
              <span className="font-semibold text-primary">browse</span>
            </span>
            <span className="text-xs text-muted-foreground/70">
              Max 50 MB file are allowed
            </span>
          </>
        )}
      </button>
      <input
        ref={inputRef}
        type="file"
        accept="image/*"
        multiple
        hidden
        onChange={(event) => {
          void addFiles(event.target.files);
          event.target.value = "";
        }}
      />

      {error && (
        <p role="alert" className="text-xs text-destructive">
          {error}
        </p>
      )}

      {photos.length > 0 && (
        <ul className="flex flex-wrap gap-3">
          {photos.map((photo, index) => (
            <li key={`${photo.fileName}-${index}`}>
              <PhotoTile
                photo={photo}
                onRemove={() => onChange(photos.filter((_, i) => i !== index))}
              />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
