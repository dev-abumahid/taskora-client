import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';

class BlogArticle {
  final String id;
  final String title;
  final String shortDesc;
  final String category;
  final String coverImage;
  final DateTime createdAt;
  final int readingTime;

  BlogArticle.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      shortDesc = json['shortDesc'] as String,
      category = json['category'] as String,
      coverImage = json['coverImage'] as String,
      createdAt = DateTime.parse(json['createdAt'] as String),
      readingTime = json['readingTime'] as int;

  String get metadata =>
      '${DateFormat.yMMMd().format(createdAt.toLocal())} · $readingTime min read';
}

class BlogDetail extends BlogArticle {
  final String description;

  BlogDetail.fromJson(super.json)
    : description = json['description'] as String,
      super.fromJson();

  Map<String, dynamic> get fields => {
    'title': title,
    'shortDesc': shortDesc,
    'category': category,
    'readingTime': readingTime,
    'coverImage': coverImage,
    'description': description,
  };
}

class BlogResults {
  final List<BlogArticle> items;
  final int page;
  final int total;
  final int totalPages;

  BlogResults.fromJson(Map<String, dynamic> json)
    : items = (json['items'] as List)
          .cast<Map<String, dynamic>>()
          .map(BlogArticle.fromJson)
          .toList(),
      page = json['page'] as int,
      total = json['total'] as int,
      totalPages = json['totalPages'] as int;
}

typedef BlogQuery = ({int page, int limit, String search, String category});

class BlogRepository {
  final Dio client;
  BlogRepository(this.client);

  String _path(String id) => '${AppEndpoints.blogs}/${Uri.encodeComponent(id)}';

  Future<BlogResults> list(BlogQuery query) async {
    final response = await client.get(
      AppEndpoints.blogs,
      queryParameters: {
        'page': query.page,
        'limit': query.limit,
        'sortBy': 'createdAt',
        'order': 'DESC',
        if (query.search.isNotEmpty) 'search': query.search,
        if (query.category.isNotEmpty) 'category': query.category,
      },
    );
    return BlogResults.fromJson(response.data['data']);
  }

  Future<BlogDetail> detail(String id) async {
    final response = await client.get(_path(id));
    return BlogDetail.fromJson(response.data['data']);
  }

  Future<void> save(Map<String, dynamic> fields, {BlogDetail? original}) async {
    if (original == null) {
      await client.post(AppEndpoints.blogs, data: fields);
      return;
    }
    final previous = original.fields;
    final changes = Map.of(fields)
      ..removeWhere((key, value) => previous[key] == value);
    if (changes.isEmpty) return;
    if (changes.length == previous.length) {
      await client.put(_path(original.id), data: fields);
    } else {
      await client.patch(_path(original.id), data: changes);
    }
  }

  Future<void> delete(String id) async {
    await client.delete(_path(id));
  }
}

final blogRepositoryProvider = Provider(
  (ref) => BlogRepository(ApiClient.instance),
);
final blogListProvider = FutureProvider.autoDispose
    .family<BlogResults, BlogQuery>(
      (ref, query) => ref.watch(blogRepositoryProvider).list(query),
    );
final blogDetailProvider = FutureProvider.autoDispose
    .family<BlogDetail, String>(
      (ref, id) => ref.watch(blogRepositoryProvider).detail(id),
    );

String blogError(Object error, String fallback) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;
      if (message is List && message.isNotEmpty) return message.join('\n');
    }
  }
  return fallback;
}
