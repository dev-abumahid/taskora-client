import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../shared/models/failure.dart';
import '../../../common/in_app_delete_account/model/acc_delete_response.dart';
import '../model/create_profile/create_profile_request.dart';
import '../model/create_profile/create_profile_response.dart';
import '../model/get_profile/get_profile_response.dart';
import '../model/patch_profile/patch_profile_request.dart';
import '../model/profile/profile_completeness.dart';

final profileRepoProvider = Provider<ProfileRepo>((ref) => ProfileRepo());

class ProfileRepo {
  Future<Either<Failure, GetProfileResponse>> fetchProfile() async {
    try {
      final email = Supabase.instance.client.auth.currentUser?.email ?? '';
      final response = await ApiClient.instance.get(AppEndpoints.myProfile);

      final responseData = response.data as Map<String, dynamic>;
      responseData['data']['email'] = email;

      final profile = GetProfileResponse.fromJson(responseData);

      return Right(profile);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'] ?? 'Failed to fetch profile';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(Failure(message: 'Failed to fetch profile', statusCode: 404));
    }
  }

  Future<Either<Failure, ProfileCompleteness>> fetchCompleteness() async {
    try {
      final response = await ApiClient.instance.get(
        AppEndpoints.profileCompleteness,
      );

      final data = ProfileCompleteness.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message = e.response?.data['message'] ?? 'Failed to fetch profile';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(Failure(message: 'Failed to fetch profile', statusCode: 404));
    }
  }

  Future<Either<Failure, CreateProfileResponse>> create(
    CreateProfileRequest request,
  ) async {
    try {
      final body = request.toJson();
      final response = await ApiClient.instance.post(
        AppEndpoints.myCreateProfile,
        data: body,
      );

      final data = CreateProfileResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        try {
          final patchRequest = PatchProfileRequest(
            firstName: request.firstName,
            lastName: request.lastName,
            phone: request.phone,
            avatarUrl: request.avatarUrl,
            dateOfBirth: request.dateOfBirth,
            streetAddress: request.streetAddress,
            suburb: request.suburb,
            state: request.state,
            postcode: request.postcode,
            country: request.country,
          );
          final patchResponse = await ApiClient.instance.patch(
            AppEndpoints.myProfilePatch,
            data: patchRequest.toJson(),
          );
          return Right(CreateProfileResponse.fromJson(patchResponse.data));
        } on DioException catch (patchErr) {
          final statusCode = patchErr.response?.statusCode;
          final message =
              patchErr.response?.data['message'] ?? 'Failed to update profile.';
          return Left(Failure(message: message, statusCode: statusCode));
        }
      }
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data['message'] ?? 'Failed to create profile.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Failed to create profile', statusCode: 404),
      );
    }
  }

  Future<Either<Failure, AccDeleteResponse>> delete() async {
    try {
      final response = await ApiClient.instance.delete(AppEndpoints.myProfile);

      final data = AccDeleteResponse.fromJson(response.data);

      return Right(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final message =
          e.response?.data['message'] ?? 'Failed to delete profile.';

      return Left(Failure(message: message, statusCode: statusCode));
    } catch (e) {
      return Left(
        Failure(message: 'Failed to delete profile', statusCode: 404),
      );
    }
  }
}
