import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/seeker/post_task/model/create_job_request.dart';

enum PostTaskStatus { idle, loading, success, failure }

class PostTaskState {
  final PostTaskStatus status;
  final String? errorMessage;

  const PostTaskState({this.status = PostTaskStatus.idle, this.errorMessage});

  PostTaskState copyWith({PostTaskStatus? status, String? errorMessage}) {
    return PostTaskState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class PostTaskNotifier extends Notifier<PostTaskState> {
  @override
  PostTaskState build() => const PostTaskState();

  Future<bool> createJob(CreateJobRequest request) async {
    state = state.copyWith(status: PostTaskStatus.loading, errorMessage: null);
    try {
      final response = await ApiClient.instance.post(
        AppEndpoints.jobs,
        data: request.toJson(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        state = state.copyWith(status: PostTaskStatus.success);
        return true;
      } else {
        state = state.copyWith(
          status: PostTaskStatus.failure,
          errorMessage: 'Failed to create job.',
        );
        return false;
      }
    } on DioException catch (e) {
      state = state.copyWith(
        status: PostTaskStatus.failure,
        errorMessage: e.response?.data['message'] ?? 'Something went wrong.',
      );
      return false;
    }
  }

  void reset() => state = const PostTaskState();
}

final postTaskProvider =
    NotifierProvider.autoDispose<PostTaskNotifier, PostTaskState>(
      PostTaskNotifier.new,
    );
