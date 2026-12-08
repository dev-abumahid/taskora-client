import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/features/auth/viewmodel/auth_viewmodel.dart';

/// Minimal profile data shown in the navigation bar avatar.
class NavProfile {
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String? email;

  const NavProfile({this.firstName, this.lastName, this.avatarUrl, this.email});
}

/// Fetches the authenticated user's basic profile for the nav bar avatar.
///
/// Automatically re-fetches when auth state changes (login / logout).
/// Call `ref.invalidate(navProfileProvider)` after a profile-picture update
/// to force a fresh fetch and update the avatar immediately.
final navProfileProvider = FutureProvider<NavProfile?>((ref) async {
  final auth = ref.watch(authViewmodelProvider);
  final isAuthenticated = auth.value?.isAuthenticated ?? false;
  if (!isAuthenticated) return null;

  final userRole = auth.value?.authResponse?.user.role;
  if (userRole == AppConstants.roleAdmin) {
    final user = sb.Supabase.instance.client.auth.currentUser;
    if (user != null) {
      return NavProfile(
        firstName: user.userMetadata?['first_name'] as String?,
        lastName: user.userMetadata?['last_name'] as String?,
        email: user.email,
      );
    }
    return null;
  }

  try {
    final response = await ApiClient.instance.get(AppEndpoints.myProfile);
    if (response.statusCode == 200) {
      final body = response.data;
      final Map<String, dynamic>? profileMap;
      if (body is Map && body['data'] is Map) {
        profileMap = body['data'] as Map<String, dynamic>;
      } else if (body is Map) {
        profileMap = body as Map<String, dynamic>;
      } else {
        profileMap = null;
      }

      if (profileMap != null) {
        // Fallback to auth identity if API profile response misses email keys
        final sbUser = sb.Supabase.instance.client.auth.currentUser;
        return NavProfile(
          firstName: profileMap['firstName'] as String?,
          lastName: profileMap['lastName'] as String?,
          avatarUrl: profileMap['avatarUrl'] as String?,
          email: (profileMap['email'] as String?) ?? sbUser?.email,
        );
      }
    }
  } catch (_) {
    // Fall through to Supabase metadata fallback.
  }

  // Fallback: read first/last name and email from Supabase auth metadata/user config.
  // This is always available immediately after login even if /me hasn't loaded.
  final user = sb.Supabase.instance.client.auth.currentUser;
  if (user != null) {
    return NavProfile(
      firstName: user.userMetadata?['first_name'] as String?,
      lastName: user.userMetadata?['last_name'] as String?,
      email: user.email,
    );
  }

  return null;
});
