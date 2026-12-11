import type {
  PostTaskFormValues,
  PostTaskPhoto,
} from "@/components/post-task/post-task-options";
import { buildCreateJobRequest } from "@/components/post-task/post-task-request";
import { getApiErrorMessage } from "@/lib/api-error";
import { useCreateJobMutation } from "@/redux/apis/post-task.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import { useState } from "react";

/** The upload endpoint takes at most 10 files per request. */
const UPLOAD_BATCH = 10;

/** File from a photo's data URL preview. */
async function photoToFile(photo: PostTaskPhoto) {
  const blob = await (await fetch(photo.previewUrl)).blob();
  return new File([blob], photo.fileName || "photo.jpg", { type: blob.type });
}

/**
 * Uploads the photos still on this device (folder "jobs"), then posts the
 * request (POST /jobs). `submit` resolves to an error message, or `null`.
 */
export function usePostTaskSubmit() {
  const [uploadFiles] = useUploadFilesMutation();
  const [createJob] = useCreateJobMutation();
  const [isUploading, setIsUploading] = useState(false);
  const [isPosting, setIsPosting] = useState(false);

  /** The photos with blob URLs, or an error message. */
  const uploadPending = async (
    photos: PostTaskPhoto[],
  ): Promise<PostTaskPhoto[] | string> => {
    const pending = photos.filter((photo) => !photo.fileUrl);
    if (pending.length === 0) return photos;

    setIsUploading(true);
    try {
      const files = await Promise.all(pending.map(photoToFile));
      const urls: string[] = [];
      for (let start = 0; start < files.length; start += UPLOAD_BATCH) {
        const result = await uploadFiles({
          files: files.slice(start, start + UPLOAD_BATCH),
          folder: "jobs",
        });
        if (result.error) {
          return getApiErrorMessage(result.error, "Photo upload failed");
        }
        urls.push(...result.data.map((file) => file.url));
      }
      const uploaded = [...urls];
      return photos.map((photo) =>
        photo.fileUrl ? photo : { ...photo, fileUrl: uploaded.shift() ?? "" },
      );
    } catch (error) {
      return `Photo upload failed: ${String(error)}`;
    } finally {
      setIsUploading(false);
    }
  };

  const submit = async (values: PostTaskFormValues) => {
    const photos = await uploadPending(values.photos);
    if (typeof photos === "string") return photos;

    setIsPosting(true);
    const result = await createJob(
      buildCreateJobRequest({ ...values, photos }),
    );
    setIsPosting(false);
    return result.error
      ? getApiErrorMessage(result.error, "Failed to post job")
      : null;
  };

  return { submit, isBusy: isUploading || isPosting };
}
