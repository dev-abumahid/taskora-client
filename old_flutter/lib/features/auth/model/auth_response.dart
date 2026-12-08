import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Lightweight user model returned inside auth responses.
class AuthUser {
  final String id;
  final String fullName;
  final String email;
  final String role;

  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String? ?? '',
    fullName: json['full_name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    role: json['role'] as String? ?? '',
  );

  factory AuthUser.fromSupabaseUser(sb.User user) => AuthUser(
    id: user.id,
    fullName: user.userMetadata?['full_name'] as String? ?? '',
    email: user.email ?? '',
    role: user.userMetadata?['role'] as String? ?? '',
  );
}

/// Response model for sign-in and sign-up.
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final AuthUser user;
  final String? pendingRedirectTo;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.pendingRedirectTo,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    accessToken: json['access_token'] as String? ?? '',
    refreshToken: json['refresh_token'] as String? ?? '',
    user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
  );

  factory AuthResponse.fromSupabaseSession(
    sb.Session session, {
    String? pendingRedirectTo,
  }) => AuthResponse(
    accessToken: session.accessToken,
    refreshToken: session.refreshToken ?? '',
    user: AuthUser.fromSupabaseUser(session.user),
    pendingRedirectTo: pendingRedirectTo,
  );

  AuthResponse copyWith({String? pendingRedirectTo}) => AuthResponse(
    accessToken: accessToken,
    refreshToken: refreshToken,
    user: user,
    pendingRedirectTo: pendingRedirectTo ?? this.pendingRedirectTo,
  );
}

/// Simple confirmation response (e.g. forgot-password, logout).
class MessageResponse {
  final String message;

  const MessageResponse({required this.message});

  factory MessageResponse.fromJson(Map<String, dynamic> json) =>
      MessageResponse(message: json['message'] as String? ?? '');
}
