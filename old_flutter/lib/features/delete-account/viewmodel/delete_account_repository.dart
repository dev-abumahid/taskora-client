import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/model/delete_account/delete_account_request.dart';
import 'package:service_marketplace_au_frontend/features/delete-account/model/delete_account/delete_account_response.dart';

final deleteAccountRepositoryProvider = Provider<DeleteAccountRepository>(
  (ref) => DeleteAccountRepository(),
);

class DeleteAccountRepository {
  /// Deletes the authenticated user's account from the system.
  Future<DeleteAccountResponse> deleteAccount({
    required DeleteAccountRequest request,
  }) async {
    try {
      final response = await ApiClient.instance.delete(AppEndpoints.myProfile);

      debugPrint('Delete Account Success: ${response.data}');

      return DeleteAccountResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Repository Error (deleteAccount): $e');
      rethrow;
    }
  }
}
