import type {
  T_admin_category,
  T_admin_category_input,
  T_admin_category_skill,
} from "@/types/admin-category";

type TextItem = { value: string };

/** A skill already saved on the category; `original` tracks unsaved edits. */
export type ExistingSkillValue = {
  skillId: string;
  name: string;
  original: string;
};

export type CategoryFormValues = {
  name: string;
  mcc: string;
  services: TextItem[];
  /** Skills to create: sent with the category on create, added on edit. */
  newSkills: TextItem[];
  existingSkills: ExistingSkillValue[];
  iconUrl: string;
  bannerUrl: string;
  cover: string;
  subCover: string;
};

export type CategoryMediaKey = "iconUrl" | "bannerUrl" | "cover" | "subCover";

export const CATEGORY_MEDIA: { key: CategoryMediaKey; label: string }[] = [
  { key: "iconUrl", label: "Icon" },
  { key: "bannerUrl", label: "Banner" },
  { key: "cover", label: "Cover Image" },
  { key: "subCover", label: "SubCover Image" },
];

const items = (values: string[]) => values.map((value) => ({ value }));

export const toSkillValue = (
  skill: T_admin_category_skill,
): ExistingSkillValue => ({
  skillId: skill.id,
  name: skill.name,
  original: skill.name,
});

/**
 * Starting values. A new category starts with one empty service and skill
 * row; an edited one lists its saved skills separately.
 */
export function toCategoryFormValues(
  category?: T_admin_category,
  skills: T_admin_category_skill[] = [],
): CategoryFormValues {
  return {
    name: category?.name ?? "",
    mcc: category?.mcc ?? "",
    services: category ? items(category.services) : [{ value: "" }],
    newSkills: category ? [] : [{ value: "" }],
    existingSkills: skills.map(toSkillValue),
    iconUrl: category?.iconUrl ?? "",
    bannerUrl: category?.bannerUrl ?? "",
    cover: category?.cover ?? "",
    subCover: category?.subCover ?? "",
  };
}

export const filledValues = (list: TextItem[]) =>
  list.map(({ value }) => value.trim()).filter(Boolean);

export function toCategoryInput(
  values: CategoryFormValues,
): T_admin_category_input {
  return {
    name: values.name.trim(),
    mcc: values.mcc.trim() || undefined,
    services: filledValues(values.services),
    skills: filledValues(values.newSkills),
    iconUrl: values.iconUrl || undefined,
    bannerUrl: values.bannerUrl || undefined,
    cover: values.cover || undefined,
    subCover: values.subCover || undefined,
  };
}
