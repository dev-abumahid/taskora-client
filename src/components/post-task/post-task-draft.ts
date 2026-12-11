import {
  DEFAULT_POST_TASK_VALUES,
  type PostTaskFormValues,
} from "./post-task-options";

/** Same key as TaskDraftService in the Flutter app. */
const DRAFT_KEY = "pending_post_task_draft";

/**
 * A guest's task, kept while they sign in (task_draft_service.dart).
 * Values not in the draft fall back to the defaults.
 */
export const postTaskDraft = {
  load(): PostTaskFormValues {
    try {
      const raw = localStorage.getItem(DRAFT_KEY);
      if (!raw) return DEFAULT_POST_TASK_VALUES;
      const draft = JSON.parse(raw) as Partial<PostTaskFormValues>;
      return { ...DEFAULT_POST_TASK_VALUES, ...draft };
    } catch {
      localStorage.removeItem(DRAFT_KEY);
      return DEFAULT_POST_TASK_VALUES;
    }
  },

  save(values: PostTaskFormValues) {
    try {
      localStorage.setItem(DRAFT_KEY, JSON.stringify(values));
    } catch {
      // Photos can exceed the storage quota: keep the rest of the task.
      localStorage.setItem(
        DRAFT_KEY,
        JSON.stringify({ ...values, photos: [] }),
      );
    }
  },

  clear() {
    localStorage.removeItem(DRAFT_KEY);
  },
};
