import { Button } from "@/components/ui/button";
import { getApiErrorMessage } from "@/lib/api-error";
import { useAddCategorySkillsMutation } from "@/redux/apis/admin-category.api";
import { LoaderCircle, Save } from "lucide-react";
import { useFieldArray, useFormContext, useWatch } from "react-hook-form";
import {
  filledValues,
  toSkillValue,
  type CategoryFormValues,
} from "./category-form-values";
import { CategoryTextListField } from "./category-text-list-field";
import { ExistingSkillRow } from "./existing-skill-row";

type CategorySkillsEditorProps = {
  categoryId: string;
  onError: (message: string) => void;
};

/**
 * Skills of an existing category: saved skills can be renamed or deleted
 * straight away, and new ones added now or with "Save Changes".
 */
export function CategorySkillsEditor({
  categoryId,
  onError,
}: CategorySkillsEditorProps) {
  const { control } = useFormContext<CategoryFormValues>();
  const existing = useFieldArray({
    control,
    name: "existingSkills",
    keyName: "key",
  });
  const newSkills = useFieldArray({ control, name: "newSkills" });
  const pending = filledValues(useWatch({ control, name: "newSkills" }));
  const [addSkills, { isLoading: isAdding }] = useAddCategorySkillsMutation();

  const addNow = async () => {
    const result = await addSkills({ categoryId, skills: pending });
    if ("error" in result) {
      return onError(getApiErrorMessage(result.error, "Could not add skills."));
    }
    const known = new Set(existing.fields.map((skill) => skill.skillId));
    existing.append(
      result.data.filter((skill) => !known.has(skill.id)).map(toSkillValue),
    );
    newSkills.replace([]);
  };

  return (
    <div className="space-y-4 rounded-xl border p-4">
      <section className="space-y-2" aria-labelledby="existing-skills">
        <h3
          id="existing-skills"
          className="text-sm font-medium text-foreground"
        >
          Skills ({existing.fields.length})
        </h3>
        {existing.fields.length === 0 ? (
          <p className="rounded-lg border border-dashed px-3 py-4 text-center text-xs text-muted-foreground">
            No skills under this category yet. Add one below.
          </p>
        ) : (
          <ul className="space-y-2">
            {existing.fields.map((skill, index) => (
              <ExistingSkillRow
                key={skill.key}
                index={index}
                categoryId={categoryId}
                onDeleted={() => existing.remove(index)}
                onError={onError}
              />
            ))}
          </ul>
        )}
      </section>

      <CategoryTextListField
        name="newSkills"
        title="New skills to add"
        noun="skill"
        addLabel="Add New Skill"
        emptyMessage='Click "Add New Skill" to add one.'
        footer={
          pending.length > 0 && (
            <Button
              type="button"
              variant="outline"
              size="sm"
              disabled={isAdding}
              onClick={() => void addNow()}
            >
              {isAdding ? (
                <LoaderCircle className="animate-spin" aria-hidden />
              ) : (
                <Save aria-hidden />
              )}
              Save New Skills
            </Button>
          )
        }
      />
    </div>
  );
}
