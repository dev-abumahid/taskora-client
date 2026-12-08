import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategorySkillsServices {
  final List<String> skills;
  final List<String> services;

  const CategorySkillsServices({required this.skills, required this.services});

  factory CategorySkillsServices.empty() =>
      const CategorySkillsServices(skills: [], services: []);
}

final categorySkillsServicesProvider =
    FutureProvider.family<CategorySkillsServices, String>((
      ref,
      categoryName,
    ) async {
      try {
        final jsonString = await rootBundle.loadString(
          'assets/categories/categories_skills_services.json',
        );
        final List<dynamic> jsonData = jsonDecode(jsonString);

        final normalizedSearchName = categoryName.toLowerCase().trim();

        for (final categoryObj in jsonData) {
          if (categoryObj is Map<String, dynamic>) {
            // Match root category name?
            final catName =
                (categoryObj['category'] as String?)?.toLowerCase().trim() ??
                '';

            final professions =
                categoryObj['professions'] as List<dynamic>? ?? [];

            for (final professionObj in professions) {
              if (professionObj is Map<String, dynamic>) {
                final profName =
                    (professionObj['name'] as String?)?.toLowerCase().trim() ??
                    '';

                // If the profession matches the passed categoryName
                final isMatch =
                    profName == normalizedSearchName ||
                    catName == normalizedSearchName ||
                    (profName.length > 3 &&
                        normalizedSearchName.contains(profName)) ||
                    (normalizedSearchName.length > 3 &&
                        profName.contains(normalizedSearchName));

                if (isMatch) {
                  final skillsList =
                      (professionObj['skills'] as List<dynamic>? ?? [])
                          .map((e) => e.toString())
                          .toList();
                  final servicesList =
                      (professionObj['services'] as List<dynamic>? ?? [])
                          .map((e) => e.toString())
                          .toList();

                  return CategorySkillsServices(
                    skills: skillsList,
                    services: servicesList,
                  );
                }
              }
            }
          }
        }
      } catch (e) {
        // If anything fails, just return empty lists
      }

      return CategorySkillsServices.empty();
    });
