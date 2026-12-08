import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/get_professional_details/get_professional_details_response_data.dart';
import 'package:service_marketplace_au_frontend/features/provider/account_setting/model/skill_item.dart';

/// Represents a single Job Type (Category) block and the skills selected under it.
/// Index 0 is the Primary job type; indices >= 1 are Secondary job types.
class JobTypeSkillGroup {
  final String? categoryId;
  final String? categoryName;
  final List<SkillItem> selectedSkills;

  const JobTypeSkillGroup({
    this.categoryId,
    this.categoryName,
    this.selectedSkills = const [],
  });

  bool get hasCategory => categoryId != null && categoryId!.trim().isNotEmpty;

  JobTypeSkillGroup copyWith({
    String? categoryId,
    String? categoryName,
    List<SkillItem>? selectedSkills,
    bool clearCategory = false,
  }) {
    return JobTypeSkillGroup(
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      categoryName: clearCategory ? null : (categoryName ?? this.categoryName),
      selectedSkills: selectedSkills ?? this.selectedSkills,
    );
  }
}

/// Hydrates [JobTypeSkillGroup] blocks from existing professional details.
///
/// If the backend's `skillLinks` don't carry `categoryId`, [fetchCategorySkills]
/// is called per category to place each saved skill under its parent category block.
Future<List<JobTypeSkillGroup>> hydrateJobTypeSkillGroups(
  GetProfessionalDetailsResponseData data,
  Future<List<SkillItem>> Function(String categoryId) fetchCategorySkills,
) async {
  if (data.categoryIds.isEmpty) {
    return const [JobTypeSkillGroup()];
  }

  final skillToCategory = <String, String>{};
  bool needsLookup = false;

  for (final link in data.skillLinks) {
    if (link.categoryId != null && link.categoryId!.isNotEmpty) {
      skillToCategory[link.id] = link.categoryId!;
    } else {
      needsLookup = true;
    }
  }

  if (needsLookup && data.skillLinks.isNotEmpty) {
    final results = await Future.wait(
      data.categoryIds.map((catId) async {
        try {
          final skills = await fetchCategorySkills(catId);
          return MapEntry(catId, skills);
        } catch (_) {
          return MapEntry(catId, <SkillItem>[]);
        }
      }),
    );

    for (final entry in results) {
      for (final skill in entry.value) {
        skillToCategory.putIfAbsent(skill.value, () => entry.key);
      }
    }
  }

  final skillsByCategory = <String, List<SkillItem>>{};
  final unmatchedSkills = <SkillItem>[];

  for (int i = 0; i < data.skillIds.length; i++) {
    final skillId = data.skillIds[i];
    final skillName = i < data.skillNames.length
        ? data.skillNames[i]
        : skillId;
    final parentCatId = skillToCategory[skillId];
    final item = SkillItem(
      value: skillId,
      label: skillName,
      categoryId: parentCatId,
    );
    if (parentCatId != null && data.categoryIds.contains(parentCatId)) {
      skillsByCategory.putIfAbsent(parentCatId, () => []).add(item);
    } else {
      unmatchedSkills.add(item);
    }
  }

  final groups = <JobTypeSkillGroup>[];
  for (int i = 0; i < data.categoryIds.length; i++) {
    final catId = data.categoryIds[i];
    final catName = i < data.categoryNames.length
        ? data.categoryNames[i]
        : catId;
    final catSkills = List<SkillItem>.from(skillsByCategory[catId] ?? []);
    if (i == 0 && unmatchedSkills.isNotEmpty) {
      catSkills.addAll(unmatchedSkills);
    }
    groups.add(
      JobTypeSkillGroup(
        categoryId: catId,
        categoryName: catName,
        selectedSkills: catSkills,
      ),
    );
  }

  return groups;
}

/// Extracts unique ordered categoryIds and skillIds for `POST/PATCH /api/me/professional-details`.
({List<String> categoryIds, List<String> skillIds}) extractCategoryAndSkillIds(
  List<JobTypeSkillGroup> groups,
) {
  final categoryIds = <String>[];
  final seenCategories = <String>{};
  final skillIds = <String>[];
  final seenSkills = <String>{};

  for (final group in groups) {
    if (group.hasCategory && seenCategories.add(group.categoryId!)) {
      categoryIds.add(group.categoryId!);
    }
    for (final skill in group.selectedSkills) {
      if (skill.value.isNotEmpty && seenSkills.add(skill.value)) {
        skillIds.add(skill.value);
      }
    }
  }

  return (categoryIds: categoryIds, skillIds: skillIds);
}
