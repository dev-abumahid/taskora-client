import { formatSnakeCase } from "@/lib/format";
import type { T_admin_user_activity } from "@/types/admin";

/** "Job Posted: Fix the fence" list in an admin user detail dialog. */
export function UserRecentActivity({
  activity,
}: {
  activity: T_admin_user_activity[];
}) {
  return (
    <div className="rounded-lg bg-muted/50 p-4">
      <h3 className="text-sm text-muted-foreground">Recent Activity</h3>
      {activity.length === 0 ? (
        <p className="mt-2 text-sm font-medium text-foreground">
          No recent activity recorded
        </p>
      ) : (
        <ul className="mt-2 space-y-1.5 text-sm text-foreground">
          {activity.map((item, index) => (
            <li key={`${item.type}-${index}`}>
              <span className="font-semibold">
                {formatSnakeCase(item.type)}:
              </span>{" "}
              {item.title}
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
