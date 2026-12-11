import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { X } from "lucide-react";
import type { PostTaskPhoto } from "./post-task-options";

type PhotoTileProps = {
  photo: PostTaskPhoto;
  onRemove: () => void;
};

/** Thumbnail with its file name and a remove button. */
export function PhotoTile({ photo, onRemove }: PhotoTileProps) {
  return (
    <div className="flex w-22.5 flex-col items-center gap-1">
      <div className="relative">
        <ImageWithFallback
          src={photo.previewUrl || photo.fileUrl}
          alt={photo.fileName}
          className="size-22.5 rounded-lg object-cover"
        />
        <button
          type="button"
          onClick={onRemove}
          aria-label={`Remove ${photo.fileName}`}
          className="absolute -top-1.5 -right-1.5 flex size-5.5 items-center justify-center rounded-full bg-destructive text-primary-foreground focus-visible:ring-3 focus-visible:ring-ring/50 focus-visible:outline-none"
        >
          <X className="size-3.5" aria-hidden />
        </button>
      </div>
      <span className="w-full truncate text-center text-xs text-muted-foreground">
        {photo.fileName}
      </span>
    </div>
  );
}
