class AiCategory {
  final String label;
  final String id; // UUID from AI response

  const AiCategory({required this.label, required this.id});

  factory AiCategory.fromJson(Map<String, dynamic> json) {
    return AiCategory(
      label: json['label'] as String,
      id: json['value'] as String,
    );
  }
}

class AiAnalysisResult {
  final String improvedDescription;
  final List<AiCategory> suggestedCategories;

  const AiAnalysisResult({
    required this.improvedDescription,
    required this.suggestedCategories,
  });

  factory AiAnalysisResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return AiAnalysisResult(
      improvedDescription: data['improved_description'] as String? ?? '',
      suggestedCategories: (data['suggested_categories'] as List)
          .map((c) => AiCategory.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}
