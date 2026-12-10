import { BlobImage } from "@/components/shared/blob-image";
import type { MdInline } from "@/lib/markdown/types";

/** Renders parsed inline Markdown as React elements (never raw HTML). */
export function MarkdownInline({ nodes }: { nodes: MdInline[] }) {
  return nodes.map((node, index) => {
    switch (node.type) {
      case "text":
        return node.value;
      case "break":
        return <br key={index} />;
      case "strong":
        return (
          <strong key={index} className="font-semibold text-foreground">
            <MarkdownInline nodes={node.children} />
          </strong>
        );
      case "em":
        return (
          <em key={index}>
            <MarkdownInline nodes={node.children} />
          </em>
        );
      case "del":
        return (
          <del key={index}>
            <MarkdownInline nodes={node.children} />
          </del>
        );
      case "code":
        return (
          <code
            key={index}
            className="rounded bg-muted px-1.5 py-0.5 font-mono text-[0.875em] text-foreground"
          >
            {node.value}
          </code>
        );
      case "image":
        return (
          <BlobImage
            key={index}
            url={node.src}
            alt={node.alt}
            className="my-4 inline-block max-h-120 w-full rounded-xl object-cover"
          />
        );
      case "link": {
        const external = /^https?:/i.test(node.href);
        return (
          <a
            key={index}
            href={node.href}
            {...(external && { target: "_blank", rel: "noopener noreferrer" })}
            className="font-medium text-primary underline underline-offset-4 hover:no-underline"
          >
            <MarkdownInline nodes={node.children} />
          </a>
        );
      }
    }
  });
}
