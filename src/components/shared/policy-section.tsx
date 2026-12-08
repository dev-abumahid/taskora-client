import { cn } from "@/lib/utils";

/** A list entry: plain text, or text with its own nested bullet list. */
export type PolicyListItem = string | { text: string; items: string[] };

/**
 * One piece of policy text:
 * - a string is a paragraph;
 * - `{ subheading }` is a small bold heading inside the section;
 * - `{ items }` is a list with an optional lead-in line (`ordered` numbers it).
 */
export type PolicyBlock =
  | string
  | { subheading: string }
  | { heading?: string; items: PolicyListItem[]; ordered?: boolean };

export type PolicySectionData = {
  title: string;
  blocks: PolicyBlock[];
};

function PolicyList({
  items,
  ordered = false,
}: {
  items: PolicyListItem[];
  ordered?: boolean;
}) {
  const List = ordered ? "ol" : "ul";
  return (
    <List
      className={cn(
        "pl-6 marker:text-primary",
        ordered ? "list-decimal marker:font-semibold" : "list-disc",
      )}
    >
      {items.map((item) =>
        typeof item === "string" ? (
          <li key={item}>{item}</li>
        ) : (
          <li key={item.text}>
            {item.text}
            <PolicyList items={item.items} />
          </li>
        ),
      )}
    </List>
  );
}

function PolicyBlockView({ block }: { block: PolicyBlock }) {
  if (typeof block === "string") return <p>{block}</p>;
  if ("subheading" in block) {
    return (
      <h3 className="-mb-3 font-semibold text-foreground">
        {block.subheading}
      </h3>
    );
  }
  return (
    <div>
      {block.heading && <p>{block.heading}</p>}
      <PolicyList items={block.items} ordered={block.ordered} />
    </div>
  );
}

/** Titled block of policy text (paragraphs, sub-headings and lists). */
export function PolicySection({ title, blocks }: PolicySectionData) {
  return (
    <section className="flex flex-col gap-2">
      <h2 className="text-xl font-bold text-foreground sm:text-2xl">{title}</h2>
      <div className="flex flex-col gap-4 leading-relaxed text-muted-foreground">
        {blocks.map((block, index) => (
          <PolicyBlockView key={index} block={block} />
        ))}
      </div>
    </section>
  );
}
