/** A small Markdown AST (CommonMark + GitHub tables, tasks, strikethrough). */

export type MdInline =
  | { type: "text"; value: string }
  | { type: "strong" | "em" | "del"; children: MdInline[] }
  | { type: "code"; value: string }
  | { type: "link"; href: string; children: MdInline[] }
  | { type: "image"; src: string; alt: string }
  | { type: "break" };

export type MdAlign = "left" | "center" | "right" | null;

export type MdListItem = {
  /** `true` / `false` for a task item, `null` otherwise. */
  checked: boolean | null;
  children: MdBlock[];
};

export type MdBlock =
  | { type: "heading"; level: 1 | 2 | 3 | 4 | 5 | 6; children: MdInline[] }
  | { type: "paragraph"; children: MdInline[] }
  | { type: "quote"; children: MdBlock[] }
  | { type: "code"; language: string; value: string }
  | { type: "rule" }
  | {
      type: "list";
      ordered: boolean;
      start: number;
      items: MdListItem[];
    }
  | {
      type: "table";
      align: MdAlign[];
      header: MdInline[][];
      rows: MdInline[][][];
    };
