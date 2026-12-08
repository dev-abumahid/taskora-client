import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FaqItem {
  final String question;
  final String answer;

  const FaqItem({required this.question, required this.answer});

  factory FaqItem.fromJson(Map<String, dynamic> json) => FaqItem(
    question: json['question'] as String? ?? '',
    answer: json['answer'] as String? ?? '',
  );
}

/// Loads FAQ items from assets/common/faq.json (bundled asset, no auth needed).
final faqProvider = FutureProvider<List<FaqItem>>((ref) async {
  final jsonString = await rootBundle.loadString('assets/common/faq.json');
  final List<dynamic> jsonData = jsonDecode(jsonString);
  return jsonData
      .whereType<Map<String, dynamic>>()
      .map(FaqItem.fromJson)
      .toList();
});
