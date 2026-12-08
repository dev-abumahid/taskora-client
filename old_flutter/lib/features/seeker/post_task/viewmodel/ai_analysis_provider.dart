import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:service_marketplace_au_frontend/core/config/app_env.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/ai_analysis_model.dart';

String get _aiAnalyzeUrl => '${AppEnv.aiBaseUrl}/analyze';

// ─── State ────────────────────────────────────────────────────────────────────

enum AiAnalysisStatus { idle, loading, success, failure }

class AiAnalysisState {
  final AiAnalysisStatus status;
  final List<AiCategory> categories;
  final AiCategory? selected;

  const AiAnalysisState({
    this.status = AiAnalysisStatus.idle,
    this.categories = const [],
    this.selected,
  });

  bool get hasResults => categories.isNotEmpty;

  AiAnalysisState copyWith({
    AiAnalysisStatus? status,
    List<AiCategory>? categories,
    AiCategory? selected,
    bool clearSelected = false,
  }) {
    return AiAnalysisState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      selected: clearSelected ? null : (selected ?? this.selected),
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AiAnalysisNotifier extends Notifier<AiAnalysisState> {
  static final Dio _dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Dynamic Setup: Avoid dart:io on Flutter Web
    if (!kIsWeb) {
      dio.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();

          // ONLY FOR LOCAL DEVELOPMENT BYPASS
          if (kDebugMode) {
            client.badCertificateCallback =
                (X509Certificate cert, String host, int port) => true;
          }
          return client;
        },
      );
    }

    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger());
    }

    return dio;
  }

  @override
  AiAnalysisState build() => const AiAnalysisState();

  /// Sends description to AI and updates state with suggested categories.
  Future<void> analyze(String description) async {
    if (description.trim().isEmpty) {
      state = const AiAnalysisState();
      return;
    }

    state = state.copyWith(status: AiAnalysisStatus.loading);
    debugPrint('[AI] analyze() called with: "$description"');

    try {
      debugPrint('[AI] Sending POST to $_aiAnalyzeUrl');
      final response = await _dio.post(
        _aiAnalyzeUrl,
        data: {'problem': description.trim()},
        options: Options(validateStatus: (s) => s != null && s < 500),
      );

      debugPrint('[AI] Response status: ${response.statusCode}');
      debugPrint('[AI] Response data: ${response.data}');

      final result = AiAnalysisResult.fromJson(
        response.data as Map<String, dynamic>,
      );

      state = AiAnalysisState(
        status: AiAnalysisStatus.success,
        categories: result.suggestedCategories,
        selected: result.suggestedCategories.isNotEmpty
            ? result.suggestedCategories.first
            : null,
      );
    } on DioException catch (e) {
      debugPrint('[AI] DioException: ${e.type} | ${e.message}');
      debugPrint('[AI] DioException response: ${e.response}');
      debugPrint('[AI] DioException error: ${e.error}');
      state = state.copyWith(status: AiAnalysisStatus.failure);
    } catch (e, st) {
      debugPrint('[AI] Unknown error: $e');
      debugPrint('[AI] StackTrace: $st');
      state = state.copyWith(status: AiAnalysisStatus.failure);
    }
  }

  /// Called when the user manually picks an AI-suggested category.
  void selectCategory(AiCategory category) {
    state = state.copyWith(selected: category);
  }

  /// Clears the selected AI category (e.g. when user switches to a standard category).
  void clearSelection() {
    if (state.selected != null) {
      state = state.copyWith(clearSelected: true);
    }
  }

  /// Resets AI state (e.g. when description is cleared).
  void reset() {
    state = const AiAnalysisState();
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final aiAnalysisProvider =
    NotifierProvider.autoDispose<AiAnalysisNotifier, AiAnalysisState>(
      AiAnalysisNotifier.new,
    );
