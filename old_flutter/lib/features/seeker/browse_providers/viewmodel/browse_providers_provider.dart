import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/home/model/provider_model.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class BrowseProvidersState {
  final List<ProviderModel> providers;
  final bool isLoading;
  final bool isPaginationLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;
  final int totalPages;

  // Active filter params
  final String categoryId;
  final String skillId;
  final String stateFilter;
  final double? minRate;
  final double? maxRate;
  final String sortBy;
  final String order;

  const BrowseProvidersState({
    this.providers = const [],
    this.isLoading = false,
    this.isPaginationLoading = false,
    this.error,
    this.hasMore = false,
    this.currentPage = 0,
    this.totalPages = 1,
    this.categoryId = '',
    this.skillId = '',
    this.stateFilter = '',
    this.minRate,
    this.maxRate,
    this.sortBy = 'newest',
    this.order = 'DESC',
  });

  BrowseProvidersState copyWith({
    List<ProviderModel>? providers,
    bool? isLoading,
    bool? isPaginationLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
    int? totalPages,
    String? categoryId,
    String? skillId,
    String? stateFilter,
    double? minRate,
    double? maxRate,
    bool clearMinRate = false,
    bool clearMaxRate = false,
    String? sortBy,
    String? order,
    bool clearError = false,
  }) {
    return BrowseProvidersState(
      providers: providers ?? this.providers,
      isLoading: isLoading ?? this.isLoading,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      categoryId: categoryId ?? this.categoryId,
      skillId: skillId ?? this.skillId,
      stateFilter: stateFilter ?? this.stateFilter,
      minRate: clearMinRate ? null : (minRate ?? this.minRate),
      maxRate: clearMaxRate ? null : (maxRate ?? this.maxRate),
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class BrowseProvidersNotifier extends Notifier<BrowseProvidersState> {
  @override
  BrowseProvidersState build() {
    return const BrowseProvidersState();
  }

  static const int _limit = 12;

  /// Called when the user taps Search with new filter values.
  Future<void> search({
    String categoryId = '',
    String skillId = '',
    String stateFilter = '',
    double? minRate,
    double? maxRate,
    String sortBy = 'newest',
    String order = 'DESC',
  }) async {
    state = state.copyWith(
      providers: [],
      categoryId: categoryId,
      skillId: skillId,
      stateFilter: stateFilter,
      minRate: minRate,
      maxRate: maxRate,
      clearMinRate: minRate == null,
      clearMaxRate: maxRate == null,
      sortBy: sortBy,
      order: order,
    );
    await _fetch(page: 1, replace: true);
  }

  /// Loads the next page (View More).
  Future<void> loadMore() async {
    if (state.isLoading || state.isPaginationLoading || !state.hasMore) return;
    await _fetch(page: state.currentPage + 1, replace: false);
  }

  /// Toggles the favorite status of a provider in the local state.
  void toggleFavoriteLocally(String providerId, bool isFavourite) {
    final updatedProviders = state.providers.map((p) {
      if (p.id == providerId) {
        return p.copyWith(isFavourite: isFavourite);
      }
      return p;
    }).toList();

    state = state.copyWith(providers: updatedProviders);
  }

  Future<void> _fetch({required int page, required bool replace}) async {
    state = state.copyWith(
      isLoading: replace,
      isPaginationLoading: !replace,
      clearError: true,
    );

    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': _limit,
        'sortBy': state.sortBy,
        'order': state.order,
      };
      if (state.categoryId.isNotEmpty) {
        queryParams['categoryId'] = state.categoryId;
      }
      if (state.skillId.isNotEmpty) {
        queryParams['skillId'] = state.skillId;
      }
      if (state.stateFilter.isNotEmpty) {
        queryParams['state'] = state.stateFilter;
      }
      if (state.minRate != null) {
        queryParams['minRate'] = state.minRate;
      }
      if (state.maxRate != null) {
        queryParams['maxRate'] = state.maxRate;
      }

      final response = await ApiClient.instance.get(
        AppEndpoints.providers,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        List<dynamic> raw = [];
        int totalPages = 1;

        if (data is Map) {
          final inner = data['data'];
          if (inner is Map && inner['items'] is List) {
            raw = inner['items'] as List<dynamic>;
            totalPages = (inner['totalPages'] as num?)?.toInt() ?? 1;
          } else if (inner is List) {
            raw = inner;
          }
        } else if (data is List) {
          raw = data;
        }

        final fetched = raw
            .map((e) => ProviderModel.fromJson(e as Map<String, dynamic>))
            .toList();

        state = state.copyWith(
          providers: replace ? fetched : [...state.providers, ...fetched],
          isLoading: false,
          isPaginationLoading: false,
          currentPage: page,
          totalPages: totalPages,
          hasMore: page < totalPages,
        );
      } else {
        throw Exception('Failed to load providers');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        state = state.copyWith(
          isLoading: false,
          isPaginationLoading: false,
          providers: replace ? [] : state.providers,
          hasMore: false,
          clearError: true,
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        isPaginationLoading: false,
        error: e.message ?? 'Failed to load providers',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isPaginationLoading: false,
        error: e.toString(),
      );
    }
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final browseProvidersProvider =
    NotifierProvider.autoDispose<BrowseProvidersNotifier, BrowseProvidersState>(
      BrowseProvidersNotifier.new,
    );
