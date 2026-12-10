/**
 * Converts pasted HTML (from a web page, Google Docs, Word, another editor)
 * into Markdown, keeping structure and basic marks but not colours or fonts.
 */

const BLOCK_TAGS = new Set([
  "p",
  "h1",
  "h2",
  "h3",
  "h4",
  "h5",
  "h6",
  "ul",
  "ol",
  "li",
  "blockquote",
  "pre",
  "hr",
  "table",
  "div",
  "section",
  "article",
  "main",
  "header",
  "footer",
  "figure",
]);

const isElement = (node: Node): node is Element =>
  node.nodeType === Node.ELEMENT_NODE;

const tagOf = (node: Node) =>
  isElement(node) ? node.tagName.toLowerCase() : "";

/** Wraps text in a mark, keeping surrounding spaces outside it. */
function mark(text: string, marker: string) {
  const match = /^(\s*)([\s\S]*?)(\s*)$/.exec(text);
  if (!match || !match[2]) return text;
  return `${match[1]}${marker}${match[2]}${marker}${match[3]}`;
}

function inline(node: Node): string {
  if (node.nodeType === Node.TEXT_NODE) {
    return (node.textContent ?? "").replace(/\s+/g, " ");
  }
  if (!isElement(node)) return "";

  const tag = tagOf(node);
  if (tag === "br") return "  \n";
  if (tag === "img") {
    const src = node.getAttribute("src");
    return src ? `![${node.getAttribute("alt") ?? ""}](${src})` : "";
  }
  if (tag === "code") return `\`${node.textContent ?? ""}\``;

  let text = Array.from(node.childNodes).map(inline).join("");
  if (tag === "a") {
    const href = node.getAttribute("href");
    return href && text.trim() ? `[${text.trim()}](${href})` : text;
  }

  const style = (node.getAttribute("style") ?? "").toLowerCase();
  const weight = /font-weight:\s*([\w-]+)/.exec(style)?.[1];
  const bold = weight
    ? weight === "bold" || Number(weight) >= 600
    : tag === "b" || tag === "strong";
  const italic =
    tag === "em" || tag === "i" || /font-style:\s*(italic|oblique)/.test(style);
  const strike =
    ["del", "s", "strike"].includes(tag) || style.includes("line-through");

  if (strike) text = mark(text, "~~");
  if (italic) text = mark(text, "_");
  if (bold) text = mark(text, "**");
  return text;
}

const inlineText = (element: Element) =>
  Array.from(element.childNodes).map(inline).join("").trim();

function listItem(item: Element, marker: string) {
  const content = item.cloneNode(true) as Element;
  const nested = Array.from(content.children).filter((child) =>
    ["ul", "ol"].includes(tagOf(child)),
  );
  nested.forEach((child) => child.remove());

  const checkbox = content.querySelector('input[type="checkbox"]');
  const task = checkbox
    ? checkbox.hasAttribute("checked")
      ? "[x] "
      : "[ ] "
    : "";
  checkbox?.remove();

  const indent = " ".repeat(marker.length + 1);
  const lines = [
    ...blocks(content).split("\n"),
    ...nested.flatMap((list) => block(list).split("\n")),
  ].filter((line, index) => index === 0 || line.trim());
  return lines
    .map((line, index) =>
      index === 0 ? `${marker} ${task}${line}` : `${indent}${line}`,
    )
    .join("\n");
}

function table(element: Element) {
  const rows = Array.from(element.querySelectorAll("tr")).map((row) =>
    Array.from(row.children).map((cell) =>
      inlineText(cell).replace(/\|/g, "\\|"),
    ),
  );
  if (rows.length === 0) return "";
  const width = Math.max(...rows.map((row) => row.length));
  const line = (cells: string[]) =>
    `| ${Array.from({ length: width }, (_, i) => cells[i] ?? "").join(" | ")} |`;
  return [
    line(rows[0]),
    line(Array.from({ length: width }, () => "---")),
    ...rows.slice(1).map(line),
  ].join("\n");
}

function block(element: Element): string {
  const tag = tagOf(element);
  const heading = /^h([1-6])$/.exec(tag);
  if (heading)
    return `${"#".repeat(Number(heading[1]))} ${inlineText(element)}`;

  switch (tag) {
    case "p":
      return inlineText(element);
    case "hr":
      return "---";
    case "pre":
      return `\`\`\`\n${(element.textContent ?? "").replace(/\n$/, "")}\n\`\`\``;
    case "blockquote":
      return blocks(element)
        .split("\n")
        .map((line) => (line ? `> ${line}` : ">"))
        .join("\n");
    case "ul":
    case "ol":
      return Array.from(element.children)
        .filter((child) => tagOf(child) === "li")
        .map((item, index) =>
          listItem(item, tag === "ol" ? `${index + 1}.` : "-"),
        )
        .join("\n");
    case "table":
      return table(element);
    default:
      return blocks(element);
  }
}

/** Block children become paragraphs; runs of inline nodes are joined. */
function blocks(element: Element): string {
  const output: string[] = [];
  let run = "";
  const flush = () => {
    if (run.trim()) output.push(run.trim());
    run = "";
  };

  for (const child of Array.from(element.childNodes)) {
    if (BLOCK_TAGS.has(tagOf(child))) {
      flush();
      const text = block(child as Element);
      if (text.trim()) output.push(text);
    } else {
      run += inline(child);
    }
  }
  flush();
  return output.join("\n\n");
}

export function htmlToMarkdown(html: string): string {
  const document = new DOMParser().parseFromString(html, "text/html");
  document
    .querySelectorAll(
      'script, style, noscript, button, [hidden], [aria-hidden="true"]',
    )
    .forEach((element) => element.remove());
  return blocks(document.body)
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}
