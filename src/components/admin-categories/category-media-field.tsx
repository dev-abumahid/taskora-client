import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import { ImageUp, LoaderCircle } from "lucide-react";
import { useId, useRef, type ChangeEvent } from "react";
import { CategoryImage } from "./category-image";

type CategoryMediaFieldProps = {
  label: string;
  value: string;
  onChange: (blobUrl: string) => void;
  onError: (message: string) => void;
};

/** Picks an image, uploads it to the "categories" folder and keeps its URL. */
export function CategoryMediaField({
  label,
  value,
  onChange,
  onError,
}: CategoryMediaFieldProps) {
  const inputId = useId();
  const inputRef = useRef<HTMLInputElement>(null);
  const [uploadFiles, { isLoading }] = useUploadFilesMutation();

  const upload = async (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    event.target.value = "";
    if (!file) return;
    const result = await uploadFiles({ files: [file], folder: "categories" });
    if ("error" in result) {
      return onError(
        getApiErrorMessage(
          result.error,
          `Failed to upload ${label.toLowerCase()}.`,
        ),
      );
    }
    const uploaded = result.data[0]?.url;
    if (uploaded) onChange(uploaded);
  };

  return (
    <div className="space-y-2 rounded-xl border p-3">
      <p className="text-sm font-medium text-foreground">{label}</p>
      <CategoryImage
        url={value || undefined}
        alt={value ? label : ""}
        className="aspect-video w-full rounded-lg object-cover"
        iconClassName="size-6"
      />
      <input
        ref={inputRef}
        id={inputId}
        type="file"
        accept="image/*"
        className="sr-only"
        tabIndex={-1}
        aria-label={`Upload ${label}`}
        onChange={(event) => void upload(event)}
      />
      <Button
        type="button"
        variant="outline"
        size="sm"
        className="w-full"
        disabled={isLoading}
        onClick={() => inputRef.current?.click()}
      >
        {isLoading ? (
          <LoaderCircle className="animate-spin" aria-hidden />
        ) : (
          <ImageUp aria-hidden />
        )}
        {isLoading ? "Uploading..." : value ? "Replace image" : "Upload image"}
      </Button>
    </div>
  );
}
