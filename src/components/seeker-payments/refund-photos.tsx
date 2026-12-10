import { PhotoGallery } from "@/components/shared/photo-gallery";
import { Skeleton } from "@/components/ui/skeleton";
import { useGetReadUrlsQuery } from "@/redux/apis/storage.api";

type RefundPhotosProps = {
  attachments: string[];
  label: string;
};

/** Evidence photos of a refund, read through short-lived URLs. */
export function RefundPhotos({ attachments, label }: RefundPhotosProps) {
  const { data: urls, isLoading, isError } = useGetReadUrlsQuery(attachments);

  if (isLoading) {
    return (
      <div className="flex gap-3" aria-busy="true">
        {attachments.map((url) => (
          <Skeleton key={url} className="size-24 shrink-0 rounded-lg" />
        ))}
      </div>
    );
  }
  if (isError || !urls?.length) return null;
  return <PhotoGallery urls={urls} label={label} />;
}
