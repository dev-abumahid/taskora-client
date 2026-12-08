import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/viewmodel/category_provider.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/job_type_skill_group.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/skill_item.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/viewmodel/skills_provider.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/custom_paginated_searchable_dropdown.dart';

/// Responsive section for managing Primary & Secondary Job Types and their
/// category-scoped Skills (`GET /api/categories` -> `GET /api/categories/all-skills/:categoryId`).
class JobTypeSkillsSection extends ConsumerWidget {
  final List<JobTypeSkillGroup> groups;
  final ValueChanged<List<JobTypeSkillGroup>> onChanged;
  final bool isMobileStyle;

  const JobTypeSkillsSection({
    super.key,
    required this.groups,
    required this.onChanged,
    this.isMobileStyle = false,
  });

  void _addSecondaryGroup() {
    onChanged([...groups, const JobTypeSkillGroup()]);
  }

  void _removeGroup(int index) {
    if (index <= 0 || index >= groups.length) return;
    final updated = List<JobTypeSkillGroup>.from(groups)..removeAt(index);
    onChanged(updated);
  }

  void _updateGroupCategory(int index, String categoryId, String categoryName) {
    final current = groups[index];
    final isSameCategory = current.categoryId == categoryId;
    final updated = List<JobTypeSkillGroup>.from(groups);
    updated[index] = current.copyWith(
      categoryId: categoryId,
      categoryName: categoryName,
      // Clear skills if the category changed since skills are category-scoped
      selectedSkills: isSameCategory ? current.selectedSkills : const [],
    );
    onChanged(updated);
  }

  void _updateGroupSkills(int index, List<SkillItem> skills) {
    final updated = List<JobTypeSkillGroup>.from(groups);
    updated[index] = updated[index].copyWith(selectedSkills: skills);
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final effectiveGroups = groups.isEmpty
        ? const [JobTypeSkillGroup()]
        : groups;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header + "+ Add More"
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Job Types & Skills',
                        style: TextStyle(
                          fontSize: isMobileStyle
                              ? AppDimens.fontLg
                              : AppDimens.fontMd,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        ' *',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Choose a job type first, then select the skills under that category.',
                    style: TextStyle(
                      fontSize: AppDimens.fontXs,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            TextButton.icon(
              onPressed: _addSecondaryGroup,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add More'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.smMd,
                  vertical: AppDimens.xs,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                ),
                textStyle: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.smMd),

        // Primary + Secondary cards
        ...List.generate(effectiveGroups.length, (index) {
          final group = effectiveGroups[index];
          final otherSelectedIds = effectiveGroups
              .asMap()
              .entries
              .where((e) => e.key != index && e.value.hasCategory)
              .map((e) => e.value.categoryId!)
              .toSet();

          return Padding(
            padding: EdgeInsets.only(
              bottom: index < effectiveGroups.length - 1 ? AppDimens.md : 0,
            ),
            child: _JobTypeSkillCard(
              key: ValueKey('group_${index}_${group.categoryId ?? "empty"}'),
              index: index,
              isPrimary: index == 0,
              group: group,
              excludedCategoryIds: otherSelectedIds,
              isMobileStyle: isMobileStyle,
              onCategorySelected: (id, name) =>
                  _updateGroupCategory(index, id, name),
              onSkillsChanged: (skills) => _updateGroupSkills(index, skills),
              onRemove: index > 0 ? () => _removeGroup(index) : null,
            ),
          );
        }),
      ],
    );
  }
}

class _JobTypeSkillCard extends ConsumerStatefulWidget {
  final int index;
  final bool isPrimary;
  final JobTypeSkillGroup group;
  final Set<String> excludedCategoryIds;
  final bool isMobileStyle;
  final void Function(String id, String name) onCategorySelected;
  final ValueChanged<List<SkillItem>> onSkillsChanged;
  final VoidCallback? onRemove;

  const _JobTypeSkillCard({
    super.key,
    required this.index,
    required this.isPrimary,
    required this.group,
    required this.excludedCategoryIds,
    required this.isMobileStyle,
    required this.onCategorySelected,
    required this.onSkillsChanged,
    this.onRemove,
  });

  @override
  ConsumerState<_JobTypeSkillCard> createState() => _JobTypeSkillCardState();
}

class _JobTypeSkillCardState extends ConsumerState<_JobTypeSkillCard> {
  bool _skillsExpanded = false;
  final TextEditingController _skillSearchCtrl = TextEditingController();
  String _skillSearchQuery = '';

  @override
  void dispose() {
    _skillSearchCtrl.dispose();
    super.dispose();
  }

  void _toggleSkill(SkillItem skill) {
    final current = widget.group.selectedSkills;
    final exists = current.any((s) => s.value == skill.value);
    if (exists) {
      widget.onSkillsChanged(
        current.where((s) => s.value != skill.value).toList(),
      );
    } else {
      widget.onSkillsChanged([...current, skill]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasCategory = widget.group.hasCategory;
    final labelSize = widget.isMobileStyle
        ? AppDimens.fontMd
        : AppDimens.fontSm;
    final fieldPadding = widget.isMobileStyle
        ? const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.smMd,
          )
        : const EdgeInsets.symmetric(
            horizontal: AppDimens.sm,
            vertical: AppDimens.sm,
          );
    final fieldFontSize = widget.isMobileStyle
        ? AppDimens.fontMd
        : AppDimens.fontSm;

    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: widget.isPrimary
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header: Primary / Secondary badge + Remove action
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: widget.isPrimary
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: Text(
                  widget.isPrimary ? 'Primary' : 'Secondary',
                  style: TextStyle(
                    fontSize: AppDimens.fontXs,
                    fontWeight: FontWeight.w700,
                    color: widget.isPrimary
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.onRemove != null)
                InkWell(
                  onTap: widget.onRemove,
                  borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Remove',
                          style: TextStyle(
                            fontSize: AppDimens.fontXs,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.smMd),

          // Job Type (Category) selector
          CustomPaginatedSearchableDropdown<({String value, String label})>(
            key: ValueKey(
              'dropdown_${widget.index}_${widget.group.categoryId ?? "none"}',
            ),
            labelText: 'Job Type',
            hintText: 'Search and select job type (e.g., Carpentry)...',
            defaultLabel:
                widget.group.categoryName ??
                'Search and select job type (e.g., Carpentry)...',
            isRequired: widget.isPrimary,
            labelTextSize: labelSize,
            labelWeight: FontWeight.w600,
            labelTextColor: AppColors.textPrimary,
            padding: fieldPadding,
            fontSize: fieldFontSize,
            border: const BorderSide(width: 1, color: AppColors.cardBorder),
            itemLabel: (item) => item.label,
            onSearch: (query, page, limit) async {
              final categoryResponse = await ref.read(
                searchableCategoryProvider((page, query)).future,
              );
              return categoryResponse.items
                  .where((e) => !widget.excludedCategoryIds.contains(e.value))
                  .map((e) => (value: e.value, label: e.level))
                  .toList();
            },
            onItemSelected: (selected) {
              setState(() {
                _skillsExpanded = true;
                _skillSearchCtrl.clear();
                _skillSearchQuery = '';
              });
              widget.onCategorySelected(selected.value, selected.label);
            },
          ),
          const SizedBox(height: AppDimens.md),

          // Skills label row
          Row(
            children: [
              Text(
                'Skills',
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (widget.isPrimary)
                const Text(
                  ' *',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (widget.group.selectedSkills.isNotEmpty) ...[
                const SizedBox(width: AppDimens.xs),
                Text(
                  '(${widget.group.selectedSkills.length} selected)',
                  style: const TextStyle(
                    fontSize: AppDimens.fontXs,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppDimens.xs),

          if (!hasCategory)
            Container(
              width: double.infinity,
              padding: fieldPadding,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(
                    child: Text(
                      'Select a Job Type above to choose skills',
                      style: TextStyle(
                        fontSize: fieldFontSize,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            _buildCategorySkillsPicker(
              categoryId: widget.group.categoryId!,
              fieldPadding: fieldPadding,
              fieldFontSize: fieldFontSize,
            ),

          // Selected skills chips
          if (widget.group.selectedSkills.isNotEmpty) ...[
            const SizedBox(height: AppDimens.sm),
            Wrap(
              spacing: AppDimens.xs,
              runSpacing: AppDimens.xs,
              children: widget.group.selectedSkills.map((skill) {
                return Chip(
                  label: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      skill.label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: AppDimens.fontXs,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  deleteIcon: const Icon(
                    Icons.close,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  onDeleted: () => _toggleSkill(skill),
                  backgroundColor: AppColors.primaryLight,
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategorySkillsPicker({
    required String categoryId,
    required EdgeInsetsGeometry fieldPadding,
    required double fieldFontSize,
  }) {
    final skillsAsync = ref.watch(categorySkillsProvider(categoryId));

    return skillsAsync.when(
      loading: () => Container(
        width: double.infinity,
        padding: fieldPadding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppDimens.sm),
            Text(
              'Loading skills...',
              style: TextStyle(
                fontSize: fieldFontSize,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      error: (err, _) => Container(
        width: double.infinity,
        padding: fieldPadding,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Failed to load skills for this category.',
                style: TextStyle(
                  fontSize: AppDimens.fontXs,
                  color: AppColors.error,
                ),
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(categorySkillsProvider(categoryId)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Retry', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
      data: (skills) {
        if (skills.isEmpty) {
          return Container(
            width: double.infinity,
            padding: fieldPadding,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Text(
              'No skills available for this job type yet.',
              style: TextStyle(
                fontSize: fieldFontSize,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        final query = _skillSearchQuery.trim().toLowerCase();
        final filtered = query.isEmpty
            ? skills
            : skills
                .where((s) => s.label.toLowerCase().contains(query))
                .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trigger / header bar
            InkWell(
              onTap: () => setState(() => _skillsExpanded = !_skillsExpanded),
              borderRadius: BorderRadius.circular(5),
              child: Container(
                width: double.infinity,
                padding: fieldPadding,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: _skillsExpanded
                        ? AppColors.primary
                        : AppColors.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.group.selectedSkills.isEmpty
                            ? 'Select skills (${skills.length} available)...'
                            : '${widget.group.selectedSkills.length} of ${skills.length} skills selected',
                        style: TextStyle(
                          fontSize: fieldFontSize,
                          color: widget.group.selectedSkills.isEmpty
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      _skillsExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),

            // Expandable inline searchable multi-select checklist
            if (_skillsExpanded) ...[
              const SizedBox(height: AppDimens.xs),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Search + Select/Clear row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 36,
                              child: TextField(
                                controller: _skillSearchCtrl,
                                onChanged: (val) =>
                                    setState(() => _skillSearchQuery = val),
                                style: const TextStyle(
                                  fontSize: AppDimens.fontSm,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Filter skills...',
                                  hintStyle: const TextStyle(
                                    fontSize: AppDimens.fontSm,
                                    color: AppColors.textHint,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 16,
                                    color: AppColors.textHint,
                                  ),
                                  suffixIcon: _skillSearchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 14,
                                          ),
                                          onPressed: () {
                                            _skillSearchCtrl.clear();
                                            setState(
                                              () => _skillSearchQuery = '',
                                            );
                                          },
                                        )
                                      : null,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: const BorderSide(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              final allSelected =
                                  widget.group.selectedSkills.length ==
                                  skills.length;
                              widget.onSkillsChanged(
                                allSelected ? const [] : List.from(skills),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              widget.group.selectedSkills.length ==
                                      skills.length
                                  ? 'Clear All'
                                  : 'Select All',
                              style: const TextStyle(
                                fontSize: AppDimens.fontXs,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.cardBorder),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: filtered.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: Text(
                                'No matching skills found',
                                style: TextStyle(
                                  fontSize: AppDimens.fontSm,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              itemBuilder: (context, idx) {
                                final skill = filtered[idx];
                                final isSelected = widget.group.selectedSkills
                                    .any((s) => s.value == skill.value);
                                return InkWell(
                                  onTap: () => _toggleSkill(skill),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.check_box
                                              : Icons.check_box_outline_blank,
                                          size: 18,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            skill.label,
                                            style: TextStyle(
                                              fontSize: fieldFontSize,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
