import { parseMarkdown } from "@/lib/markdown/parse-blocks";
import { useMemo } from "react";
import { MarkdownBlocks } from "./markdown-blocks";

/** The article text (Markdown, or HTML for older articles). */
export function ArticleBody({ body }: { body: string }) {
  const blocks = useMemo(() => parseMarkdown(body), [body]);

  if (blocks.length === 0) {
    return (
      <p className="text-muted-foreground italic">
        This article has no content yet.
      </p>
    );
  }
  return (
    <div className="text-base leading-relaxed break-words text-foreground/85 sm:text-[1.0625rem]">
      <MarkdownBlocks blocks={blocks} />
    </div>
  );
}
