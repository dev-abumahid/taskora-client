/** Saves base64-encoded bytes as a file through a temporary link. */
export function downloadBase64(
  base64: string,
  fileName: string,
  mimeType = "application/octet-stream",
) {
  const binary = atob(base64);
  const bytes = Uint8Array.from(binary, (char) => char.charCodeAt(0));
  const url = URL.createObjectURL(new Blob([bytes], { type: mimeType }));
  const link = document.createElement("a");
  link.href = url;
  link.download = fileName;
  link.click();
  URL.revokeObjectURL(url);
}
