class LoginRequest {
  final String email;
  final String password;
  final String? selectedRole;
  final bool isAdminLogin;

  const LoginRequest({
    required this.email,
    required this.password,
    this.selectedRole,
    this.isAdminLogin = false,
  });

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

/// Request model for POST /auth/register
class RegisterRequest {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String role;

  const RegisterRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.role,
  });

  String get fullName => '${firstName.trim()} ${lastName.trim()}'.trim();

  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'full_name': fullName,
    'email': email,
    'password': password,
    'role': role,
  };
}

/// Request model for POST /auth/forgot-password
class ForgotPasswordRequest {
  final String email;

  const ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() => {'email': email};
}

/// Request model for POST /api/me/profile
class ProfileUpdateRequest {
  final String firstName;
  final String lastName;
  final String? phone;
  final String? avatarUrl;
  final String? dateOfBirth;
  final String? streetAddress;
  final String? suburb;
  final String? state;
  final String? postcode;
  final String? country;

  const ProfileUpdateRequest({
    required this.firstName,
    required this.lastName,
    this.phone,
    this.avatarUrl,
    this.dateOfBirth,
    this.streetAddress,
    this.suburb,
    this.state,
    this.postcode,
    this.country,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'firstName': firstName, 'lastName': lastName};
    if (phone != null) map['phone'] = phone;
    if (avatarUrl != null) map['avatarUrl'] = avatarUrl;
    if (dateOfBirth != null) map['dateOfBirth'] = dateOfBirth;
    if (streetAddress != null) map['streetAddress'] = streetAddress;
    if (suburb != null) map['suburb'] = suburb;
    if (state != null) map['state'] = state;
    if (postcode != null) map['postcode'] = postcode;
    if (country != null) map['country'] = country;
    return map;
  }
}
