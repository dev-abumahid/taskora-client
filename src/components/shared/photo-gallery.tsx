import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogTitle,
} from "@/components/ui/dialog";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { useState } from "react";
import { ImageWithFallback } from "./image-with-fallback";

type PhotoGalleryProps = {
  urls: string[];
  /** Used in the photos' alt text, e.g. the job title. */
  label: string;
};

/** A scrollable row of thumbnails; clicking one opens it full size. */
export function PhotoGallery({ urls, label }: PhotoGalleryProps) {
  const [openIndex, setOpenIndex] = useState<number | null>(null);
  const count = urls.length;
  const step = (delta: number) =>
    setOpenIndex((index) =>
      index === null ? index : (index + delta + count) % count,
    );

  return (
    <>
      <ul className="flex gap-3 overflow-x-auto pb-1">
        {urls.map((url, index) => (
          <li key={url + index} className="shrink-0">
            <button
              type="button"
              onClick={() => setOpenIndex(index)}
              className="block overflow-hidden rounded-xl focus-visible:ring-2 focus-visible:ring-ring/50 focus-visible:outline-none"
              aria-label={`Open photo ${index + 1} of ${count}`}
            >
              <ImageWithFallback
                src={url}
                alt={`${label}, photo ${index + 1}`}
                loading="lazy"
                className="h-30 w-40 object-cover transition-transform hover:scale-105"
              />
            </button>
          </li>
        ))}
      </ul>

      <Dialog
        open={openIndex !== null}
        onOpenChange={(open) => !open && setOpenIndex(null)}
      >
        <DialogContent className="gap-3 p-3 sm:max-w-3xl">
          <DialogTitle className="sr-only">{label} photos</DialogTitle>
          <DialogDescription className="text-sm text-muted-foreground">
            Photo {(openIndex ?? 0) + 1} of {count}
          </DialogDescription>
          {openIndex !== null && (
            <ImageWithFallback
              src={urls[openIndex]}
              alt={`${label}, photo ${openIndex + 1}`}
              className="max-h-[70vh] w-full rounded-lg bg-muted object-contain"
            />
          )}
          {count > 1 && (
            <div className="flex justify-between">
              <Button
                variant="outline"
                size="icon"
                onClick={() => step(-1)}
                aria-label="Previous photo"
              >
                <ChevronLeft />
              </Button>
              <Button
                variant="outline"
                size="icon"
                onClick={() => step(1)}
                aria-label="Next photo"
              >
                <ChevronRight />
              </Button>
            </div>
          )}
        </DialogContent>
      </Dialog>
    </>
  );
}
