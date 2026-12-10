import { Textarea } from "@/components/ui/textarea";
import { htmlToMarkdown } from "@/lib/html-to-markdown";
import { insertText } from "@/lib/markdown-editing";
import { cn } from "@/lib/utils";
import { useRef, type ClipboardEvent } from "react";
import { useFormContext } from "react-hook-form";
import type { BlogFormValues } from "./blog-editor-values";
import { MarkdownToolbar } from "./markdown-toolbar";

/**
 * The article body as Markdown, with a formatting toolbar. Pasting formatted
 * content (web pages, docs) keeps headings, lists, links and emphasis.
 */
export function MarkdownBodyField() {
  const {
    register,
    formState: { errors, isSubmitting },
  } = useFormContext<BlogFormValues>();
  const textareaRef = useRef<HTMLTextAreaElement | null>(null);
  const { ref, ...field } = register("description", {
    validate: (value) =>
      Boolean(value.trim()) || "Write the article body before publishing.",
  });
  const error = errors.description?.message;

  const onPaste = (event: ClipboardEvent<HTMLTextAreaElement>) => {
    const html = event.clipboardData.getData("text/html");
    if (!html) return;
    const markdown = htmlToMarkdown(html);
    if (!markdown) return;
    event.preventDefault();
    insertText(event.currentTarget, markdown);
  };

  return (
    <div className="space-y-2">
      <label
        htmlFor="blog-body"
        className="text-sm font-medium text-foreground"
      >
        Article body
      </label>
      <div
        className={cn(
          "overflow-hidden rounded-lg border bg-card focus-within:ring-3 focus-within:ring-ring/50",
          error && "border-destructive",
        )}
      >
        <MarkdownToolbar textareaRef={textareaRef} disabled={isSubmitting} />
        <Textarea
          id="blog-body"
          placeholder="Write or paste your article… (Markdown supported)"
          aria-invalid={Boolean(error)}
          aria-describedby={error ? "blog-body-error" : "blog-body-hint"}
          className="min-h-56 resize-y rounded-none border-0 font-mono text-sm shadow-none focus-visible:ring-0 sm:min-h-72"
          onPaste={onPaste}
          ref={(element) => {
            ref(element);
            textareaRef.current = element;
          }}
          {...field}
        />
      </div>
      {error ? (
        <p id="blog-body-error" className="text-xs text-destructive">
          {error}
        </p>
      ) : (
        <p id="blog-body-hint" className="text-xs text-muted-foreground">
          Uses Markdown: **bold**, _italic_, ## heading, - list, [link](url).
        </p>
      )}
    </div>
  );
}
