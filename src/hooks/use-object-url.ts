import { useEffect, useMemo } from "react";

/** A temporary `blob:` URL for previewing a local file; revoked when it changes. */
export function useObjectUrl(file: File | null | undefined) {
  const url = useMemo(() => (file ? URL.createObjectURL(file) : ""), [file]);
  useEffect(() => () => URL.revokeObjectURL(url), [url]);
  return url;
}
