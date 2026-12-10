import { htmlToMarkdown } from "@/lib/html-to-markdown";
import { parseInline } from "./parse-inline";
import type { MdAlign, MdBlock, MdListItem } from "./types";

const FENCE = /^ {0,3}(`{3,}|~{3,})\s*([^`\s]*)/;
const HEADING = /^ {0,3}(#{1,6})(?:\s+(.*?))?(?:\s+#+)?\s*$/;
const RULE = /^ {0,3}([-*_])(?:\s*\1){2,}\s*$/;
const QUOTE = /^ {0,3}> ?(.*)$/;
const LIST_ITEM = /^( {0,3})([-*+]|(\d{1,9})[.)])(\s+|$)(.*)$/;
const TABLE_DIVIDER = /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$/;

const isBlank = (line: string) => !line.trim();

/** Lines that end a paragraph without a blank line. */
const startsBlock = (line: string) =>
  FENCE.test(line) ||
  HEADING.test(line) ||
  RULE.test(line) ||
  QUOTE.test(line) ||
  LIST_ITEM.test(line);

function splitRow(line: string) {
  const trimmed = line
    .trim()
    .replace(/^\|/, "")
    .replace(/(?<!\\)\|$/, "");
  return trimmed.split(/(?<!\\)\|/).map((cell) => cell.trim());
}

function toAlign(cell: string): MdAlign {
  const left = cell.startsWith(":");
  const right = cell.endsWith(":");
  if (left && right) return "center";
  if (right) return "right";
  if (left) return "left";
  return null;
}

/** Collects one list (same marker kind) starting at `start`. */
function parseList(lines: string[], start: number) {
  const first = LIST_ITEM.exec(lines[start])!;
  const ordered = Boolean(first[3]);
  const items: MdListItem[] = [];
  let i = start;

  while (i < lines.length) {
    const match = LIST_ITEM.exec(lines[i]);
    if (!match || Boolean(match[3]) !== ordered) break;
    const contentIndent =
      match[1].length + match[2].length + (match[4].length || 1);
    const body = [match[5]];
    i++;

    // Indented lines (and lazy paragraph lines) belong to this item.
    while (i < lines.length) {
      const line = lines[i];
      if (isBlank(line)) {
        const next = lines.slice(i + 1).find((value) => !isBlank(value));
        if (next === undefined || next.search(/\S/) < contentIndent) break;
        body.push("");
      } else if (line.search(/\S/) >= contentIndent) {
        body.push(line.slice(contentIndent));
      } else if (!startsBlock(line) && !isBlank(body[body.length - 1])) {
        body.push(line.trim());
      } else {
        break;
      }
      i++;
    }
    while (i < lines.length && isBlank(lines[i])) {
      const next = lines.slice(i + 1).find((value) => !isBlank(value));
      const nextItem = next !== undefined ? LIST_ITEM.exec(next) : null;
      if (!nextItem || Boolean(nextItem[3]) !== ordered) break;
      i++;
    }

    const task = /^\[([ xX])\]\s+/.exec(body[0]);
    if (task) body[0] = body[0].slice(task[0].length);
    items.push({
      checked: task ? task[1].toLowerCase() === "x" : null,
      children: parseLines(body),
    });
  }

  return {
    block: {
      type: "list",
      ordered,
      start: ordered ? Number(first[3]) : 1,
      items,
    } satisfies MdBlock,
    end: i,
  };
}

function parseLines(lines: string[]): MdBlock[] {
  const blocks: MdBlock[] = [];
  let i = 0;

  while (i < lines.length) {
    const line = lines[i];
    if (isBlank(line)) {
      i++;
      continue;
    }

    const fence = FENCE.exec(line);
    if (fence) {
      const marker = fence[1];
      const code: string[] = [];
      i++;
      while (
        i < lines.length &&
        !new RegExp(`^ {0,3}${marker[0]}{${marker.length},}\\s*$`).test(
          lines[i],
        )
      ) {
        code.push(lines[i]);
        i++;
      }
      i++;
      blocks.push({ type: "code", language: fence[2], value: code.join("\n") });
      continue;
    }

    const heading = HEADING.exec(line);
    if (heading) {
      blocks.push({
        type: "heading",
        level: heading[1].length as 1 | 2 | 3 | 4 | 5 | 6,
        children: parseInline(heading[2] ?? ""),
      });
      i++;
      continue;
    }

    if (RULE.test(line)) {
      blocks.push({ type: "rule" });
      i++;
      continue;
    }

    if (QUOTE.test(line)) {
      const quoted: string[] = [];
      while (i < lines.length && !isBlank(lines[i])) {
        const match = QUOTE.exec(lines[i]);
        quoted.push(match ? match[1] : lines[i]);
        i++;
      }
      blocks.push({ type: "quote", children: parseLines(quoted) });
      continue;
    }

    if (LIST_ITEM.test(line)) {
      const { block, end } = parseList(lines, i);
      blocks.push(block);
      i = end;
      continue;
    }

    if (line.includes("|") && TABLE_DIVIDER.test(lines[i + 1] ?? "")) {
      const header = splitRow(line);
      const align = splitRow(lines[i + 1]).map(toAlign);
      const rows: string[][] = [];
      i += 2;
      while (i < lines.length && lines[i].includes("|") && !isBlank(lines[i])) {
        rows.push(splitRow(lines[i]));
        i++;
      }
      blocks.push({
        type: "table",
        align: header.map((_, index) => align[index] ?? null),
        header: header.map(parseInline),
        rows: rows.map((row) =>
          header.map((_, index) => parseInline(row[index] ?? "")),
        ),
      });
      continue;
    }

    const paragraph: string[] = [];
    while (
      i < lines.length &&
      !isBlank(lines[i]) &&
      (paragraph.length === 0 || !startsBlock(lines[i]))
    ) {
      // "Title\n===" and "Title\n---" are headings.
      const setext = /^ {0,3}(=+|-+)\s*$/.exec(lines[i]);
      if (setext && paragraph.length > 0) {
        blocks.push({
          type: "heading",
          level: setext[1][0] === "=" ? 1 : 2,
          children: parseInline(paragraph.join("\n").trim()),
        });
        paragraph.length = 0;
        i++;
        break;
      }
      paragraph.push(lines[i]);
      i++;
    }
    if (paragraph.length > 0) {
      blocks.push({
        type: "paragraph",
        children: parseInline(paragraph.join("\n").trim()),
      });
    }
  }
  return blocks;
}

/** Older articles may be stored as HTML. */
const looksLikeHtml = (body: string) =>
  /^\s*<(?:!doctype\s+html|[a-z][\w-]*(?:\s[^>]*|\/?)>)/i.test(body);

/**
 * Parses an article body. HTML is converted to Markdown first, so no stored
 * markup ever reaches the page as HTML.
 */
export function parseMarkdown(body: string): MdBlock[] {
  const source = looksLikeHtml(body) ? htmlToMarkdown(body) : body;
  return parseLines(
    source.replace(/\r\n?/g, "\n").replace(/\t/g, "    ").split("\n"),
  );
}
