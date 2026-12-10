import type { MdInline } from "./types";

const SAFE_URL = /^(https?:|mailto:|tel:|\/|#)/i;

/** Only web, mail, phone and same-site links; anything else stays text. */
export const safeUrl = (url: string) =>
  SAFE_URL.test(url.trim()) ? url.trim() : null;

const PUNCTUATION = /[!"#$%&'()*+,\-./:;<=>?@[\\\]^_`{|}~]/;

/** Finds `](url "title")` after a bracket at `open`; returns its parts. */
function linkAt(text: string, open: number) {
  let depth = 0;
  for (let i = open; i < text.length; i++) {
    const char = text[i];
    if (char === "\\") {
      i++;
    } else if (char === "[") {
      depth++;
    } else if (char === "]" && --depth === 0) {
      const target =
        /^\(\s*<?((?:[^\s()<>]|\([^\s()]*\))*)>?(?:\s+["'(][^)]*["')])?\s*\)/.exec(
          text.slice(i + 1),
        );
      if (!target) return null;
      return {
        label: text.slice(open + 1, i),
        url: target[1],
        end: i + 1 + target[0].length,
      };
    }
  }
  return null;
}

/** Index of the closing delimiter for emphasis starting at `from`. */
function closingIndex(text: string, delimiter: string, from: number) {
  for (let i = from; i < text.length; i++) {
    if (text[i] === "\\") {
      i++;
      continue;
    }
    if (text[i] === "`") {
      const run = /^`+/.exec(text.slice(i))![0];
      const end = text.indexOf(run, i + run.length);
      if (end !== -1) i = end + run.length - 1;
      continue;
    }
    if (text[i] !== delimiter[0] || i === from) continue;
    // Look at the whole run: `***both***` closes with its last characters.
    let runEnd = i;
    while (text[runEnd] === delimiter[0]) runEnd++;
    const run = runEnd - i;
    const cannotClose =
      run < delimiter.length ||
      /\s/.test(text[i - 1]) ||
      // `*` inside `**` belongs to a nested strong.
      (delimiter.length === 1 && run === 2) ||
      // `_` must not close inside a word (snake_case stays as is).
      (delimiter[0] === "_" && /\w/.test(text[runEnd] ?? ""));
    if (cannotClose) {
      i = runEnd - 1;
      continue;
    }
    return runEnd - delimiter.length;
  }
  return -1;
}

const MARKS: [string, "strong" | "em" | "del"][] = [
  ["**", "strong"],
  ["__", "strong"],
  ["~~", "del"],
  ["*", "em"],
  ["_", "em"],
];

/** Parses one paragraph's (or cell's) inline Markdown. */
export function parseInline(text: string): MdInline[] {
  const nodes: MdInline[] = [];
  let buffer = "";
  const push = (...added: MdInline[]) => {
    if (buffer) nodes.push({ type: "text", value: buffer });
    buffer = "";
    nodes.push(...added);
  };

  for (let i = 0; i < text.length; ) {
    const char = text[i];
    const rest = text.slice(i);

    if (char === "\\" && text[i + 1] === "\n") {
      push({ type: "break" });
      i += 2;
      continue;
    }
    if (char === "\\" && PUNCTUATION.test(text[i + 1] ?? "")) {
      buffer += text[i + 1];
      i += 2;
      continue;
    }
    if (char === "\n") {
      if (/ {2,}$/.test(buffer)) {
        buffer = buffer.replace(/ +$/, "");
        push({ type: "break" });
      } else {
        buffer = buffer.replace(/ +$/, "") + " ";
      }
      i++;
      while (text[i] === " ") i++;
      continue;
    }
    if (char === "`") {
      const run = /^`+/.exec(rest)![0];
      const end = text.indexOf(run, i + run.length);
      if (end !== -1) {
        const value = text.slice(i + run.length, end).replace(/\n/g, " ");
        push({
          type: "code",
          value: /^ .*[^ ].* $/.test(value) ? value.slice(1, -1) : value,
        });
        i = end + run.length;
        continue;
      }
      buffer += run;
      i += run.length;
      continue;
    }
    if (char === "!" && text[i + 1] === "[") {
      const link = linkAt(text, i + 1);
      const src = link && safeUrl(link.url);
      if (link && src) {
        push({ type: "image", src, alt: link.label });
        i = link.end;
        continue;
      }
    }
    if (char === "[") {
      const link = linkAt(text, i);
      if (link) {
        const href = safeUrl(link.url);
        const children = parseInline(link.label);
        // An unsafe target keeps the link text but drops the link.
        push(
          ...(href ? [{ type: "link" as const, href, children }] : children),
        );
        i = link.end;
        continue;
      }
    }
    if (char === "<") {
      const auto = /^<((?:https?:\/\/|mailto:)[^\s<>]+)>/i.exec(rest);
      if (auto) {
        push({
          type: "link",
          href: auto[1],
          children: [{ type: "text", value: auto[1].replace(/^mailto:/i, "") }],
        });
        i += auto[0].length;
        continue;
      }
    }

    const mark = MARKS.find(
      ([delimiter]) =>
        rest.startsWith(delimiter) &&
        !/\s/.test(text[i + delimiter.length] ?? " ") &&
        !(delimiter[0] === "_" && /\w/.test(text[i - 1] ?? "")),
    );
    if (mark) {
      const [delimiter, type] = mark;
      const close = closingIndex(text, delimiter, i + delimiter.length);
      if (close !== -1) {
        push({
          type,
          children: parseInline(text.slice(i + delimiter.length, close)),
        });
        i = close + delimiter.length;
        continue;
      }
    }

    buffer += char;
    i++;
  }
  if (buffer) nodes.push({ type: "text", value: buffer });
  return nodes;
}
