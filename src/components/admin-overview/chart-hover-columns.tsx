type ChartHoverColumnsProps = {
  /** Accessible description of each column, e.g. "Jan: $1,200". */
  descriptions: string[];
  onActiveChange: (index: number | null) => void;
};

/** Invisible, focusable column per data point that reports hover / focus. */
export function ChartHoverColumns({
  descriptions,
  onActiveChange,
}: ChartHoverColumnsProps) {
  return (
    <div
      className="absolute inset-0 grid"
      style={{
        gridTemplateColumns: `repeat(${descriptions.length}, minmax(0, 1fr))`,
      }}
      onMouseLeave={() => onActiveChange(null)}
    >
      {descriptions.map((description, index) => (
        <div
          key={index}
          tabIndex={0}
          aria-label={description}
          className="rounded-sm outline-none hover:bg-muted/40 focus-visible:bg-muted/40 focus-visible:ring-2 focus-visible:ring-ring"
          onMouseEnter={() => onActiveChange(index)}
          onFocus={() => onActiveChange(index)}
          onBlur={() => onActiveChange(null)}
        />
      ))}
    </div>
  );
}
