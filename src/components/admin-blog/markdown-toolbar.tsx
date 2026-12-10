import { Button } from "@/components/ui/button";
import { prefixLines, wrapSelection } from "@/lib/markdown-editing";
import {
  Bold,
  Code,
  Heading2,
  Heading3,
  Italic,
  Link,
  List,
  ListOrdered,
  Quote,
  Strikethrough,
  type LucideIcon,
} from "lucide-react";
import type { RefObject } from "react";

type Tool = {
  label: string;
  icon: LucideIcon;
  apply: (textarea: HTMLTextAreaElement) => void;
};

const TOOLS: Tool[] = [
  { label: "Bold", icon: Bold, apply: (t) => wrapSelection(t, "**") },
  { label: "Italic", icon: Italic, apply: (t) => wrapSelection(t, "_") },
  {
    label: "Strikethrough",
    icon: Strikethrough,
    apply: (t) => wrapSelection(t, "~~"),
  },
  { label: "Heading", icon: Heading2, apply: (t) => prefixLines(t, "## ") },
  {
    label: "Subheading",
    icon: Heading3,
    apply: (t) => prefixLines(t, "### "),
  },
  { label: "Bulleted list", icon: List, apply: (t) => prefixLines(t, "- ") },
  {
    label: "Numbered list",
    icon: ListOrdered,
    apply: (t) => prefixLines(t, "1. "),
  },
  { label: "Quote", icon: Quote, apply: (t) => prefixLines(t, "> ") },
  { label: "Inline code", icon: Code, apply: (t) => wrapSelection(t, "`") },
  {
    label: "Link",
    icon: Link,
    apply: (t) => wrapSelection(t, "[", "](https://)", "link text"),
  },
];

/** Formatting buttons that insert Markdown into the article body. */
export function MarkdownToolbar({
  textareaRef,
  disabled,
}: {
  textareaRef: RefObject<HTMLTextAreaElement | null>;
  disabled?: boolean;
}) {
  return (
    <div
      role="toolbar"
      aria-label="Formatting"
      className="flex flex-wrap gap-0.5 border-b bg-muted/50 p-1"
    >
      {TOOLS.map(({ label, icon: Icon, apply }) => (
        <Button
          key={label}
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label={label}
          title={label}
          disabled={disabled}
          onMouseDown={(event) => event.preventDefault()}
          onClick={() => {
            if (textareaRef.current) apply(textareaRef.current);
          }}
        >
          <Icon />
        </Button>
      ))}
    </div>
  );
}
