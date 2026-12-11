import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogTitle,
} from "@/components/ui/dialog";
import { ImageWithFallback } from "@/components/shared/image-with-fallback";
import { ChevronRight, X } from "lucide-react";
import type { PostTaskPhoto } from "./post-task-options";

export type TaskPreview = {
  title: string;
  location: string;
  category: string;
  duration: string;
  dateLabel: string;
  budget: string;
  description: string;
  photos: PostTaskPhoto[];
};

type TaskPreviewDialogProps = {
  preview: TaskPreview | null;
  onClose: () => void;
  onConfirm: () => void;
};

function InfoRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex gap-2 text-sm">
      <dt className="w-20 shrink-0 font-medium text-foreground">{label} :</dt>
      <dd className="min-w-0 flex-1 break-words text-muted-foreground">
        {value || "—"}
      </dd>
    </div>
  );
}

/** "Preview Your Service" before the request is posted. */
export function TaskPreviewDialog({
  preview,
  onClose,
  onConfirm,
}: TaskPreviewDialogProps) {
  return (
    <Dialog open={preview !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent
        showCloseButton={false}
        className="flex max-h-[calc(100svh-2rem)] flex-col gap-0 rounded-xl bg-card p-0 sm:max-w-115"
      >
        {preview && (
          <>
            <div className="px-5 pt-5 sm:px-6">
              <div className="flex items-start gap-2">
                <DialogTitle className="flex-1 text-xl leading-snug font-semibold text-foreground">
                  Preview Your Service
                </DialogTitle>
                <DialogClose asChild>
                  <Button
                    variant="ghost"
                    size="icon-sm"
                    aria-label="Close"
                    className="-mt-1 -mr-2 text-destructive hover:text-destructive"
                  >
                    <X className="size-5" />
                  </Button>
                </DialogClose>
              </div>
              <DialogDescription className="mt-1 text-sm leading-relaxed text-muted-foreground">
                Review your job details and choose your payment preference
                before posting.
              </DialogDescription>
            </div>

            <div className="mt-5 min-h-0 flex-1 overflow-y-auto border-y border-border px-5 py-5 sm:px-6">
              <h3 className="text-xl font-bold break-words text-primary">
                {preview.title}
              </h3>
              <dl className="mt-5 grid gap-2">
                <InfoRow label="Location" value={preview.location} />
                <div className="grid gap-2 sm:grid-cols-2 sm:gap-4">
                  <InfoRow label="Category" value={preview.category} />
                  <InfoRow
                    label="Duration"
                    value={
                      preview.dateLabel
                        ? `${preview.duration}  ${preview.dateLabel}`
                        : preview.duration
                    }
                  />
                </div>
                <InfoRow label="Budget" value={preview.budget} />
              </dl>

              <h4 className="mt-5 text-sm font-semibold text-foreground">
                Description
              </h4>
              <p className="mt-2 text-sm leading-relaxed break-words whitespace-pre-line text-muted-foreground">
                {preview.description || "—"}
              </p>

              {preview.photos.length > 0 && (
                <>
                  <h4 className="mt-5 text-sm font-semibold text-foreground">
                    Photos
                  </h4>
                  <ul className="mt-2 flex gap-2 overflow-x-auto pb-1">
                    {preview.photos.map((photo, index) => (
                      <li
                        key={`${photo.fileName}-${index}`}
                        className="shrink-0"
                      >
                        <ImageWithFallback
                          src={photo.previewUrl || photo.fileUrl}
                          alt={photo.fileName}
                          className="h-25 w-32.5 rounded-lg object-cover"
                        />
                      </li>
                    ))}
                  </ul>
                </>
              )}
            </div>

            <div className="flex flex-col gap-3 px-5 py-5 sm:flex-row sm:gap-4 sm:px-6">
              <Button
                type="button"
                variant="outline"
                onClick={onClose}
                className="h-12 flex-1 rounded-lg text-muted-foreground"
              >
                Back to Edit
              </Button>
              <Button
                type="button"
                onClick={onConfirm}
                className="h-12 flex-1 rounded-lg font-semibold"
              >
                Post Request
                <ChevronRight className="size-4" aria-hidden />
              </Button>
            </div>
          </>
        )}
      </DialogContent>
    </Dialog>
  );
}
