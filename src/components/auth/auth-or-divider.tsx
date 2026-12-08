export function AuthOrDivider() {
  return (
    <div className="flex items-center gap-4" role="separator">
      <span className="h-px flex-1 bg-border" />
      <span className="text-xs font-medium text-muted-foreground">OR</span>
      <span className="h-px flex-1 bg-border" />
    </div>
  );
}
