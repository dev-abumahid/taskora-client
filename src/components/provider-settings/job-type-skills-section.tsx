import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { useGetCategorySkillsQuery } from "@/redux/apis/provider-settings.api";
import type { T_global_category } from "@/types/category";
import { cn } from "cn";
import { Check, ChevronDown, Plus, Trash2, X } from "lucide-react";
import { useState } from "react";

export type JobTypeSkillGroup = {
  categoryId: string;
  skillIds: string[];
};

type JobTypeSkillsSectionProps = {
  groups: JobTypeSkillGroup[];
  categories: T_global_category[];
  disabled?: boolean;
  onChange: (groups: JobTypeSkillGroup[]) => void;
};

/**
 * Primary & Secondary Job Types with category-scoped multi-select Skills,
 * arranged in a 2-column grid to match the Flutter design without blank space.
 */
export function JobTypeSkillsSection({
  groups,
  categories,
  disabled = false,
  onChange,
}: JobTypeSkillsSectionProps) {
  const effectiveGroups: JobTypeSkillGroup[] =
    groups.length > 0 ? groups : [{ categoryId: "", skillIds: [] }];

  const addGroup = () => {
    onChange([...effectiveGroups, { categoryId: "", skillIds: [] }]);
  };

  const removeGroup = (index: number) => {
    if (index <= 0 || index >= effectiveGroups.length) return;
    onChange(effectiveGroups.filter((_, i) => i !== index));
  };

  const updateCategory = (index: number, categoryId: string) => {
    const next = effectiveGroups.map((group, i) => {
      if (i !== index) return group;
      return {
        categoryId,
        skillIds: group.categoryId === categoryId ? group.skillIds : [],
      };
    });
    onChange(next);
  };

  const updateSkills = (index: number, skillIds: string[]) => {
    const next = effectiveGroups.map((group, i) =>
      i === index ? { ...group, skillIds } : group,
    );
    onChange(next);
  };

  return (
    <div className="flex flex-col gap-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <p className="text-xs font-semibold text-foreground">
            Job Types &amp; Skills <span className="text-destructive">*</span>
          </p>
          <p className="text-xs text-muted-foreground">
            Choose a job type first, then select the skills under that category.
          </p>
        </div>
        <Button
          type="button"
          variant="secondary"
          size="sm"
          disabled={disabled}
          onClick={addGroup}
          className="bg-accent text-primary hover:bg-accent/80"
        >
          <Plus className="size-4" aria-hidden />
          Add More
        </Button>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        {effectiveGroups.map((group, index) => {
          const otherSelectedIds = new Set(
            effectiveGroups
              .filter((_, i) => i !== index)
              .map((g) => g.categoryId)
              .filter(Boolean),
          );

          return (
            <JobTypeSkillCard
              key={`${index}-${group.categoryId || "empty"}`}
              isPrimary={index === 0}
              group={group}
              categories={categories.filter(
                (c) => !otherSelectedIds.has(c.id),
              )}
              disabled={disabled}
              onCategoryChange={(catId) => updateCategory(index, catId)}
              onSkillsChange={(skills) => updateSkills(index, skills)}
              onRemove={index > 0 ? () => removeGroup(index) : undefined}
            />
          );
        })}
      </div>
    </div>
  );
}

function JobTypeSkillCard({
  isPrimary,
  group,
  categories,
  disabled,
  onCategoryChange,
  onSkillsChange,
  onRemove,
}: {
  isPrimary: boolean;
  group: JobTypeSkillGroup;
  categories: T_global_category[];
  disabled: boolean;
  onCategoryChange: (categoryId: string) => void;
  onSkillsChange: (skillIds: string[]) => void;
  onRemove?: () => void;
}) {
  const [skillOpen, setSkillOpen] = useState(false);
  const [skillSearch, setSkillSearch] = useState("");

  const { data: skills = [], isFetching: loadingSkills } =
    useGetCategorySkillsQuery(group.categoryId, {
      skip: !group.categoryId,
    });

  // Only keep skills that actually belong to this category once loaded.
  const validSkillIds =
    skills.length > 0
      ? group.skillIds.filter((id) => skills.some((s) => s.id === id))
      : group.skillIds;

  const selectedSkills = skills.filter((s) => validSkillIds.includes(s.id));

  const filteredSkills = skills.filter((s) =>
    s.name.toLowerCase().includes(skillSearch.trim().toLowerCase()),
  );

  const toggleSkill = (skillId: string) => {
    if (validSkillIds.includes(skillId)) {
      onSkillsChange(validSkillIds.filter((id) => id !== skillId));
    } else {
      onSkillsChange([...validSkillIds, skillId]);
    }
  };

  return (
    <div className="flex flex-col gap-3 rounded-xl border bg-card p-4">
      <div className="flex items-center justify-between gap-2">
        <span
          className={cn(
            "rounded-full px-2.5 py-0.5 text-xs font-semibold",
            isPrimary
              ? "bg-accent text-primary"
              : "bg-muted text-muted-foreground",
          )}
        >
          {isPrimary ? "Primary" : "Secondary"}
        </span>

        {onRemove && (
          <button
            type="button"
            disabled={disabled}
            onClick={onRemove}
            className="inline-flex items-center gap-1 text-xs font-semibold text-destructive hover:underline disabled:opacity-50"
          >
            <Trash2 className="size-3.5" aria-hidden />
            Remove
          </button>
        )}
      </div>

      {/* Job Type Select */}
      <div className="flex flex-col gap-1.5">
        <label className="text-xs font-semibold text-foreground">
          Job Type {isPrimary && <span className="text-destructive">*</span>}
        </label>
        <select
          value={group.categoryId}
          disabled={disabled}
          onChange={(e) => onCategoryChange(e.target.value)}
          className="flex h-9 w-full rounded-md border border-input bg-background px-3 py-1 text-sm shadow-xs focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none disabled:opacity-50"
        >
          <option value="">Select job type</option>
          {categories.map((cat) => (
            <option key={cat.id} value={cat.id}>
              {cat.name}
            </option>
          ))}
        </select>
      </div>

      {/* Skills Multi-Select Dropdown */}
      <div className="flex flex-col gap-1.5">
        <div className="flex items-center gap-1.5">
          <span className="text-xs font-semibold text-foreground">
            Skills {isPrimary && <span className="text-destructive">*</span>}
          </span>
          {selectedSkills.length > 0 && (
            <span className="text-xs font-medium text-primary">
              ({selectedSkills.length} selected)
            </span>
          )}
        </div>

        <Popover open={skillOpen} onOpenChange={setSkillOpen}>
          <PopoverTrigger asChild>
            <button
              type="button"
              disabled={disabled || !group.categoryId}
              className="flex h-9 w-full items-center justify-between rounded-md border border-input bg-background px-3 py-1 text-sm text-foreground shadow-xs hover:bg-muted/40 focus-visible:ring-1 focus-visible:ring-ring focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50"
            >
              <span className="truncate text-left">
                {!group.categoryId
                  ? "Select a job type first"
                  : loadingSkills
                    ? "Loading skills..."
                    : `${selectedSkills.length} of ${skills.length} skills selected`}
              </span>
              <ChevronDown
                className="size-4 shrink-0 text-muted-foreground"
                aria-hidden
              />
            </button>
          </PopoverTrigger>
          <PopoverContent align="start" className="w-72 p-2">
            <Input
              value={skillSearch}
              onChange={(e) => setSkillSearch(e.target.value)}
              placeholder="Search skills..."
              className="mb-2 h-8 text-xs"
            />
            <div className="max-h-52 overflow-y-auto">
              {filteredSkills.length === 0 ? (
                <p className="py-4 text-center text-xs text-muted-foreground">
                  No skills found.
                </p>
              ) : (
                <ul className="flex flex-col gap-0.5">
                  {filteredSkills.map((skill) => {
                    const checked = validSkillIds.includes(skill.id);
                    return (
                      <li key={skill.id}>
                        <button
                          type="button"
                          onClick={() => toggleSkill(skill.id)}
                          className={cn(
                            "flex w-full items-center justify-between rounded-md px-2.5 py-1.5 text-left text-xs transition-colors hover:bg-muted",
                            checked && "bg-accent font-medium text-primary",
                          )}
                        >
                          <span className="truncate">{skill.name}</span>
                          {checked && (
                            <Check className="size-3.5 shrink-0" aria-hidden />
                          )}
                        </button>
                      </li>
                    );
                  })}
                </ul>
              )}
            </div>
          </PopoverContent>
        </Popover>

        {selectedSkills.length > 0 && (
          <div className="flex flex-wrap gap-1.5 pt-1">
            {selectedSkills.map((skill) => (
              <span
                key={skill.id}
                className="inline-flex items-center gap-1 rounded-full border border-primary/30 bg-accent px-2.5 py-0.5 text-xs font-medium text-primary"
              >
                <span>{skill.name}</span>
                <button
                  type="button"
                  disabled={disabled}
                  onClick={() => toggleSkill(skill.id)}
                  aria-label={`Remove ${skill.name}`}
                  className="rounded-full p-0.5 hover:bg-primary/15"
                >
                  <X className="size-3" aria-hidden />
                </button>
              </span>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
