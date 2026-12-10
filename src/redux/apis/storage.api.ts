import type { T_chat_attachment, T_storage_folder } from "@/types/chat";
import type { ApiResponse } from "@/types/global.types";
import type { FetchBaseQueryError } from "@reduxjs/toolkit/query";
import { mimeFromName } from "@/lib/chat-normalize";
import { baseApi } from "../baseApi";

type UploadTarget = { uploadUrl: string; blobUrl: string; blobName: string };

/** The server accepts at most 10 files per upload request. */
const MAX_FILES = 10;

const storageApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    /**
     * Uploads files to Azure Blob Storage: asks the API for upload URLs
     * (POST /storage/upload-url), then PUTs each file to its URL.
     */
    uploadFiles: builder.mutation<
      T_chat_attachment[],
      { files: File[]; folder: T_storage_folder }
    >({
      async queryFn({ files, folder }, _api, _extra, baseQuery) {
        const batch = files.slice(0, MAX_FILES);
        const requests = batch.map((file) => ({
          folder,
          fileName: file.name,
          contentType: file.type || mimeFromName(file.name),
        }));
        const result = await baseQuery({
          url: "/storage/upload-url",
          method: "POST",
          body: { files: requests },
        });
        if (result.error) return { error: result.error };
        const targets = (result.data as ApiResponse<UploadTarget[]>).data ?? [];

        const uploaded: T_chat_attachment[] = [];
        for (const [index, target] of targets.entries()) {
          const file = batch[index];
          if (!file) continue;
          const response = await fetch(target.uploadUrl, {
            method: "PUT",
            headers: {
              "Content-Type": requests[index].contentType,
              "x-ms-blob-type": "BlockBlob",
            },
            body: file,
          }).catch(() => null);
          if (!response?.ok) {
            const error: FetchBaseQueryError = {
              status: "CUSTOM_ERROR",
              error: `Failed to upload ${file.name}.`,
              data: { message: `Failed to upload ${file.name}.` },
            };
            return { error };
          }
          uploaded.push({
            url: target.blobUrl,
            name: file.name,
            mimeType: requests[index].contentType,
          });
        }
        return { data: uploaded };
      },
    }),

    /** Short-lived URL to read a private blob (GET /storage/read-url). */
    getReadUrl: builder.query<string, string>({
      query: (blobUrl) => ({
        url: "/storage/read-url",
        method: "GET",
        params: { blobUrl },
      }),
      transformResponse: (
        response: { data?: { readUrl?: string }; readUrl?: string },
        _meta,
        blobUrl,
      ) => response.data?.readUrl ?? response.readUrl ?? blobUrl,
      keepUnusedDataFor: 600,
    }),

    /** Read URLs for several private blobs at once, in the same order. */
    getReadUrls: builder.query<string[], string[]>({
      async queryFn(blobUrls, _api, _extra, baseQuery) {
        const results = await Promise.all(
          blobUrls.map((blobUrl) =>
            baseQuery({
              url: "/storage/read-url",
              method: "GET",
              params: { blobUrl },
            }),
          ),
        );
        const urls = results.map((result, index) => {
          const body = result.data as
            | { data?: { readUrl?: string }; readUrl?: string }
            | undefined;
          return body?.data?.readUrl ?? body?.readUrl ?? blobUrls[index];
        });
        return { data: urls };
      },
      keepUnusedDataFor: 600,
    }),
  }),
});

export const {
  useUploadFilesMutation,
  useGetReadUrlQuery,
  useGetReadUrlsQuery,
} = storageApi;
