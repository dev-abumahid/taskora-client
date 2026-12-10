import {
  useAddCategorySkillsMutation,
  useCreateCategoryMutation,
  useUpdateCategoryMutation,
  useUpdateCategorySkillMutation,
} from "@/redux/apis/admin-category.api";
import {
  toCategoryInput,
  type CategoryFormValues,
} from "./category-form-values";

/**
 * Creates a category (with its skills), or updates one: the category itself,
 * then any renamed skills, then any new skills. Throws the first API error.
 */
export function useSaveCategory(categoryId?: string) {
  const [createCategory] = useCreateCategoryMutation();
  const [updateCategory] = useUpdateCategoryMutation();
  const [updateSkill] = useUpdateCategorySkillMutation();
  const [addSkills] = useAddCategorySkillsMutation();

  return async (values: CategoryFormValues) => {
    const input = toCategoryInput(values);
    if (!categoryId) {
      await createCategory(input).unwrap();
      return;
    }

    await updateCategory({ id: categoryId, input }).unwrap();
    for (const skill of values.existingSkills) {
      const name = skill.name.trim();
      if (name && name !== skill.original) {
        await updateSkill({
          categoryId,
          skillId: skill.skillId,
          name,
        }).unwrap();
      }
    }
    if (input.skills.length > 0) {
      await addSkills({ categoryId, skills: input.skills }).unwrap();
    }
  };
}
