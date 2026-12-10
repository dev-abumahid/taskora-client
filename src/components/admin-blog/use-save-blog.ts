import {
  useCreateBlogMutation,
  useUpdateBlogMutation,
} from "@/redux/apis/blog.api";
import { useUploadFilesMutation } from "@/redux/apis/storage.api";
import type { T_blog_detail } from "@/types/blog";
import {
  blogChanges,
  toBlogFields,
  type BlogFormValues,
} from "./blog-editor-values";

/**
 * Uploads a newly picked cover, then creates the article or sends only what
 * changed. Throws the first API error.
 */
export function useSaveBlog(original?: T_blog_detail) {
  const [uploadFiles] = useUploadFilesMutation();
  const [createBlog] = useCreateBlogMutation();
  const [updateBlog] = useUpdateBlogMutation();

  return async (values: BlogFormValues) => {
    let coverImage = values.coverImage;
    if (values.coverFile) {
      // Same storage folder as the Flutter admin.
      const [uploaded] = await uploadFiles({
        files: [values.coverFile],
        folder: "categories",
      }).unwrap();
      if (!uploaded?.url) {
        throw new Error("Cover upload failed. Please try again.");
      }
      coverImage = uploaded.url;
    }

    const fields = toBlogFields(values, coverImage);
    if (!original) {
      await createBlog(fields).unwrap();
      return;
    }
    const update = blogChanges(original, fields);
    if (update) await updateBlog(update).unwrap();
  };
}
