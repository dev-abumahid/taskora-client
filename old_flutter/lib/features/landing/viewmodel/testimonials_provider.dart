import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/landing/model/testimonial_model.dart';

final testimonialsProvider = FutureProvider.autoDispose<List<TestimonialModel>>(
  (ref) async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.platformTestimonials,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List items = [];
        if (data is Map && data['data'] is List) {
          items = data['data'] as List;
        } else if (data is List) {
          items = data;
        }
        return items
            .map((e) => TestimonialModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching testimonials: $e');
      return [];
    }
  },
);
