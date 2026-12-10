/**
 * Small helpers for editing Markdown in a plain <textarea>. Each change fires
 * an `input` event so React (and React Hook Form) pick up the new value.
 */

function commit(textarea: HTMLTextAreaElement) {
  textarea.dispatchEvent(new Event("input", { bubbles: true }));
  textarea.focus();
}

/** Replaces the selection with `text` and puts the caret after it. */
export function insertText(textarea: HTMLTextAreaElement, text: string) {
  const { selectionStart, selectionEnd } = textarea;
  textarea.setRangeText(text, selectionStart, selectionEnd, "end");
  commit(textarea);
}

/** Wraps the selection in `before` / `after`, e.g. `**` for bold. */
export function wrapSelection(
  textarea: HTMLTextAreaElement,
  before: string,
  after = before,
  placeholder = "text",
) {
  const { selectionStart, selectionEnd, value } = textarea;
  const selected = value.slice(selectionStart, selectionEnd) || placeholder;
  textarea.setRangeText(
    `${before}${selected}${after}`,
    selectionStart,
    selectionEnd,
    "end",
  );
  textarea.setSelectionRange(
    selectionStart + before.length,
    selectionStart + before.length + selected.length,
  );
  commit(textarea);
}

/**
 * Adds a prefix to each selected line (`## `, `- `, `> `, numbered when
 * `prefix` is "1. "). A line already starting with it loses it instead.
 */
export function prefixLines(textarea: HTMLTextAreaElement, prefix: string) {
  const { selectionStart, selectionEnd, value } = textarea;
  const start = value.lastIndexOf("\n", selectionStart - 1) + 1;
  const nextBreak = value.indexOf("\n", selectionEnd);
  const end = nextBreak === -1 ? value.length : nextBreak;
  const lines = value.slice(start, end).split("\n");
  const numbered = prefix === "1. ";
  const pattern = numbered ? /^\d+\.\s/ : new RegExp(`^${escape(prefix)}`);
  const remove = lines.every((line) => pattern.test(line));

  const next = lines
    .map((line, index) => {
      if (remove) return line.replace(pattern, "");
      const marker = numbered ? `${index + 1}. ` : prefix;
      return `${marker}${line.replace(/^(#{1,6}\s|[-*]\s|>\s|\d+\.\s)/, "")}`;
    })
    .join("\n");

  textarea.setRangeText(next, start, end, "select");
  commit(textarea);
}

function escape(text: string) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}
