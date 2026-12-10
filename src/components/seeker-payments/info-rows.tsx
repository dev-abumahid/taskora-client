type InfoRow = { label: string; value: string };

type InfoRowsProps = {
  rows: InfoRow[];
};

/** Label / value pairs that stack on phones (TaskInfoSection in Flutter). */
export function InfoRows({ rows }: InfoRowsProps) {
  return (
    <dl className="grid grid-cols-1 gap-x-4 gap-y-2 text-sm sm:grid-cols-[9rem_1fr]">
      {rows.map((row) => (
        <div key={row.label} className="contents">
          <dt className="text-muted-foreground">{row.label}</dt>
          <dd className="mb-1 font-medium break-words text-foreground sm:mb-0">
            {row.value}
          </dd>
        </div>
      ))}
    </dl>
  );
}
