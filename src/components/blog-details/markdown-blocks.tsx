import { cn } from "@/lib/utils";
import type { MdBlock, MdListItem } from "@/lib/markdown/types";
import { MarkdownInline } from "./markdown-inline";

/** Body headings sit under the article title, so they start at <h2>. */
const HEADING_TAGS = ["h2", "h3", "h4", "h5", "h6", "h6"] as const;

const HEADING_SIZES = [
  "text-2xl sm:text-3xl",
  "text-xl sm:text-2xl",
  "text-lg sm:text-xl",
  "text-lg",
  "text-base",
  "text-base",
];

const ALIGN = { left: "text-left", center: "text-center", right: "text-right" };

function ListItem({ item }: { item: MdListItem }) {
  const [first, ...rest] = item.children;
  // A one-paragraph item is shown inline, without paragraph spacing.
  const content =
    first?.type === "paragraph" &&
    rest.every((block) => block.type !== "paragraph") ? (
      <>
        <MarkdownInline nodes={first.children} />
        <MarkdownBlocks blocks={rest} />
      </>
    ) : (
      <MarkdownBlocks blocks={item.children} />
    );

  if (item.checked === null) return <li className="pl-1">{content}</li>;
  return (
    <li className="-ml-5 flex list-none gap-2">
      <input
        type="checkbox"
        checked={item.checked}
        readOnly
        disabled
        aria-label={item.checked ? "Done" : "Not done"}
        className="mt-1.5 size-4 shrink-0 accent-primary"
      />
      <div className="min-w-0">{content}</div>
    </li>
  );
}

function Block({ block }: { block: MdBlock }) {
  switch (block.type) {
    case "heading": {
      const Tag = HEADING_TAGS[block.level - 1];
      return (
        <Tag
          className={cn(
            "mt-8 mb-3 leading-tight font-bold tracking-tight text-foreground first:mt-0",
            HEADING_SIZES[block.level - 1],
          )}
        >
          <MarkdownInline nodes={block.children} />
        </Tag>
      );
    }
    case "paragraph":
      return (
        <p className="my-4 first:mt-0 last:mb-0">
          <MarkdownInline nodes={block.children} />
        </p>
      );
    case "quote":
      return (
        <blockquote className="my-6 border-l-4 border-primary/40 bg-accent/50 py-2 pr-4 pl-4 text-foreground/80 italic">
          <MarkdownBlocks blocks={block.children} />
        </blockquote>
      );
    case "code":
      return (
        <pre className="my-6 overflow-x-auto rounded-xl bg-muted p-4 font-mono text-sm leading-relaxed text-foreground">
          <code>{block.value}</code>
        </pre>
      );
    case "rule":
      return <hr className="my-8 border-border" />;
    case "list": {
      const Tag = block.ordered ? "ol" : "ul";
      return (
        <Tag
          start={block.ordered && block.start !== 1 ? block.start : undefined}
          className={cn(
            "my-4 space-y-1.5 pl-6 first:mt-0 last:mb-0 marker:text-primary",
            block.ordered ? "list-decimal" : "list-disc",
          )}
        >
          {block.items.map((item, index) => (
            <ListItem key={index} item={item} />
          ))}
        </Tag>
      );
    }
    case "table":
      return (
        <div className="my-6 overflow-x-auto rounded-lg border">
          <table className="w-full border-collapse text-sm">
            <thead className="bg-muted">
              <tr>
                {block.header.map((cell, index) => (
                  <th
                    key={index}
                    scope="col"
                    className={cn(
                      "max-w-64 border-b px-3 py-2 text-left font-semibold text-foreground",
                      block.align[index] && ALIGN[block.align[index]],
                    )}
                  >
                    <MarkdownInline nodes={cell} />
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y">
              {block.rows.map((row, rowIndex) => (
                <tr key={rowIndex}>
                  {row.map((cell, index) => (
                    <td
                      key={index}
                      className={cn(
                        "max-w-64 px-3 py-2 align-top",
                        block.align[index] && ALIGN[block.align[index]],
                      )}
                    >
                      <MarkdownInline nodes={cell} />
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      );
  }
}

/** Renders parsed Markdown blocks. */
export function MarkdownBlocks({ blocks }: { blocks: MdBlock[] }) {
  return blocks.map((block, index) => <Block key={index} block={block} />);
}
