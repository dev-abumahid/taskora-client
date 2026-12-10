import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useCreateEmployeeMutation,
  useDeleteEmployeeMutation,
  useGetEmployeesQuery,
  useUpdateEmployeeMutation,
} from "@/redux/apis/provider-settings.api";
import type { T_employee } from "@/types/provider-settings";
import { LoaderCircle, Pencil, Plus, Trash2, X } from "lucide-react";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { SettingsAlert, SettingsCard } from "./settings-card";

type EmployeeFormValues = {
  name: string;
  designation: string;
};

/** Team members / employees management section in the Profile tab. */
export function EmployeesSection({
  isProfileComplete,
}: {
  isProfileComplete: boolean;
}) {
  const { data: employees = [], isLoading } = useGetEmployeesQuery();
  const [createEmployee, { isLoading: isCreating }] =
    useCreateEmployeeMutation();
  const [updateEmployee, { isLoading: isUpdating }] =
    useUpdateEmployeeMutation();
  const [deleteEmployee, { isLoading: isDeleting }] =
    useDeleteEmployeeMutation();

  const [editing, setEditing] = useState<T_employee | null>(null);
  const [feedback, setFeedback] = useState<{
    type: "error" | "success";
    message: string;
  } | null>(null);

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<EmployeeFormValues>({
    defaultValues: { name: "", designation: "" },
  });

  const startEdit = (emp: T_employee) => {
    setEditing(emp);
    setFeedback(null);
    reset({ name: emp.name, designation: emp.designation });
  };

  const cancelEdit = () => {
    setEditing(null);
    reset({ name: "", designation: "" });
  };

  const onSubmit = async (values: EmployeeFormValues) => {
    setFeedback(null);
    try {
      const payload = {
        name: values.name.trim(),
        designation: values.designation.trim(),
        ...(editing?.avatarUrl ? { avatarUrl: editing.avatarUrl } : {}),
      };
      const message = editing
        ? await updateEmployee({ id: editing.id, body: payload }).unwrap()
        : await createEmployee(payload).unwrap();
      setFeedback({ type: "success", message });
      cancelEdit();
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to save employee.",
        ),
      });
    }
  };

  const handleDelete = async (id: string) => {
    setFeedback(null);
    try {
      const message = await deleteEmployee(id).unwrap();
      if (editing?.id === id) cancelEdit();
      setFeedback({ type: "success", message });
    } catch (error) {
      setFeedback({
        type: "error",
        message: getApiErrorMessage(
          error as Parameters<typeof getApiErrorMessage>[0],
          "Failed to delete employee.",
        ),
      });
    }
  };

  if (isLoading) {
    return (
      <SettingsCard title="Team & Employees">
        <div className="space-y-3" aria-busy="true">
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
        </div>
      </SettingsCard>
    );
  }

  const isBusy = isCreating || isUpdating || isDeleting;

  return (
    <SettingsCard
      title="Team & Employees"
      description="Add or manage staff members working under your business."
    >
      <div className="flex flex-col gap-4">
        {employees.length > 0 && (
          <ul className="flex flex-col gap-2">
            {employees.map((emp) => (
              <li
                key={emp.id}
                className="flex items-center justify-between gap-3 rounded-lg border p-3"
              >
                <div className="flex min-w-0 items-center gap-3">
                  <Avatar className="size-9 border">
                    <AvatarImage src={emp.avatarUrl} alt={emp.name} />
                    <AvatarFallback className="bg-primary/10 text-xs font-semibold text-primary">
                      {(emp.name[0] ?? "E").toUpperCase()}
                    </AvatarFallback>
                  </Avatar>
                  <div className="min-w-0">
                    <p className="truncate text-sm font-semibold text-foreground">
                      {emp.name}
                    </p>
                    <p className="truncate text-xs text-muted-foreground">
                      {emp.designation}
                    </p>
                  </div>
                </div>
                <div className="flex shrink-0 items-center gap-1">
                  <Button
                    type="button"
                    variant="ghost"
                    size="icon-xs"
                    disabled={isBusy || !isProfileComplete}
                    onClick={() => startEdit(emp)}
                    aria-label={`Edit ${emp.name}`}
                  >
                    <Pencil className="size-3.5" aria-hidden />
                  </Button>
                  <Button
                    type="button"
                    variant="ghost"
                    size="icon-xs"
                    disabled={isBusy || !isProfileComplete}
                    onClick={() => void handleDelete(emp.id)}
                    aria-label={`Delete ${emp.name}`}
                    className="text-destructive hover:text-destructive"
                  >
                    <Trash2 className="size-3.5" aria-hidden />
                  </Button>
                </div>
              </li>
            ))}
          </ul>
        )}

        <form
          noValidate
          onSubmit={handleSubmit(onSubmit)}
          className="flex flex-col gap-3 rounded-lg border bg-muted/30 p-4"
        >
          <div className="flex items-center justify-between">
            <h3 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
              {editing ? `Editing ${editing.name}` : "Add Employee"}
            </h3>
            {editing && (
              <Button
                type="button"
                variant="ghost"
                size="icon-xs"
                onClick={cancelEdit}
                aria-label="Cancel edit"
              >
                <X className="size-3.5" aria-hidden />
              </Button>
            )}
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <div className="flex flex-col gap-1">
              <Input
                placeholder="Employee name"
                disabled={!isProfileComplete || isBusy}
                {...register("name", { required: "Name is required" })}
              />
              {errors.name && (
                <span className="text-xs text-destructive">
                  {errors.name.message}
                </span>
              )}
            </div>
            <div className="flex flex-col gap-1">
              <Input
                placeholder="Designation (e.g. Electrician)"
                disabled={!isProfileComplete || isBusy}
                {...register("designation", {
                  required: "Designation is required",
                })}
              />
              {errors.designation && (
                <span className="text-xs text-destructive">
                  {errors.designation.message}
                </span>
              )}
            </div>
          </div>

          {feedback && (
            <SettingsAlert type={feedback.type} message={feedback.message} />
          )}

          <div>
            <Button
              type="submit"
              size="sm"
              disabled={!isProfileComplete || isBusy}
            >
              {isCreating || isUpdating ? (
                <LoaderCircle className="size-4 animate-spin" aria-hidden />
              ) : (
                <Plus className="size-4" aria-hidden />
              )}
              {editing ? "Update Employee" : "Add Employee"}
            </Button>
          </div>
        </form>
      </div>
    </SettingsCard>
  );
}
