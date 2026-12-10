import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useDeleteCategorySkillMutation,
  useUpdateCategorySkillMutation,
} from "@/redux/apis/admin-category.api";
import { Check, LoaderCircle, Trash2 } from "lucide-react";
import { useFormContext, useWatch } from "react-hook-form";
import type { CategoryFormValues } from "./category-form-values";

type ExistingSkillRowProps = {
  index: number;
  categoryId: string;
  onDeleted: () => void;
  onError: (message: string) => void;
};

/** A saved skill: rename it in place (PUT) or delete it (DELETE). */
export function ExistingSkillRow({
  index,
  categoryId,
  onDeleted,
  onError,
}: ExistingSkillRowProps) {
  const { control, register, setValue } = useFormContext<CategoryFormValues>();
  const skill = useWatch({ control, name: `existingSkills.${index}` });
  const [updateSkill, updateState] = useUpdateCategorySkillMutation();
  const [deleteSkill, deleteState] = useDeleteCategorySkillMutation();
  const busy = updateState.isLoading || deleteState.isLoading;
  const name = skill?.name.trim() ?? "";
  const isDirty = Boolean(skill) && name !== skill.original;

  const save = async () => {
    if (!name) return onError("Skill name cannot be empty.");
    const result = await updateSkill({
      categoryId,
      skillId: skill.skillId,
      name,
    });
    if ("error" in result) {
      return onError(getApiErrorMessage(result.error, "Could not save skill."));
    }
    const saved = result.data.name || name;
    setValue(`existingSkills.${index}.name`, saved);
    setValue(`existingSkills.${index}.original`, saved);
  };

  const remove = async () => {
    const result = await deleteSkill({ categoryId, skillId: skill.skillId });
    if ("error" in result) {
      return onError(
        getApiErrorMessage(result.error, "Could not delete skill."),
      );
    }
    onDeleted();
  };

  // The row can render once more while it is being removed.
  if (!skill) return null;

  return (
    <li className="flex items-center gap-2">
      <Input
        aria-label={`Skill ${index + 1}`}
        placeholder="Skill name"
        autoComplete="off"
        className="h-9"
        disabled={deleteState.isLoading}
        {...register(`existingSkills.${index}.name`)}
        onKeyDown={(event) => {
          if (event.key !== "Enter") return;
          event.preventDefault();
          if (isDirty) void save();
        }}
      />
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        aria-label="Save skill name"
        title="Save skill name"
        className="text-success hover:bg-success/10 hover:text-success"
        disabled={!isDirty || busy}
        onClick={() => void save()}
      >
        {updateState.isLoading ? (
          <LoaderCircle className="animate-spin" />
        ) : (
          <Check />
        )}
      </Button>
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        aria-label="Delete skill"
        title="Delete skill"
        className="text-destructive hover:bg-destructive/10 hover:text-destructive"
        disabled={busy}
        onClick={() => void remove()}
      >
        {deleteState.isLoading ? (
          <LoaderCircle className="animate-spin" />
        ) : (
          <Trash2 />
        )}
      </Button>
    </li>
  );
}
