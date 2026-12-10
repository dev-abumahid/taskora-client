import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import type { T_admin_user_status_filter } from "@/types/admin";

const OPTIONS: { value: T_admin_user_status_filter; label: string }[] = [
  { value: "all", label: "All statuses" },
  { value: "active", label: "Active" },
  { value: "inactive", label: "Inactive" },
];

type UserStatusFilterProps = {
  value: T_admin_user_status_filter;
  onChange: (value: T_admin_user_status_filter) => void;
};

/** All / Active / Inactive. */
export function UserStatusFilter({ value, onChange }: UserStatusFilterProps) {
  return (
    <Select
      value={value}
      onValueChange={(next) => onChange(next as T_admin_user_status_filter)}
    >
      <SelectTrigger
        aria-label="Status"
        className="w-full bg-card data-[size=default]:h-10 sm:w-40"
      >
        <SelectValue />
      </SelectTrigger>
      <SelectContent position="popper" align="end">
        {OPTIONS.map((option) => (
          <SelectItem key={option.value} value={option.value}>
            {option.label}
          </SelectItem>
        ))}
      </SelectContent>
    </Select>
  );
}
