class CreateProfileRequest {
  final String firstName;
  final String lastName;
  final String phone;
  final String? avatarUrl;
  final String? dateOfBirth;
  final String streetAddress;
  final String suburb;
  final String state;
  final String postcode;
  final String country;

  const CreateProfileRequest({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.avatarUrl,
    this.dateOfBirth,
    required this.streetAddress,
    required this.suburb,
    required this.state,
    required this.postcode,
    required this.country,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'dateOfBirth': dateOfBirth,
      'streetAddress': streetAddress,
      'suburb': suburb,
      'state': state,
      'postcode': postcode,
      'country': country,
    };
  }

  factory CreateProfileRequest.fromJson(Map<String, dynamic> json) {
    return CreateProfileRequest(
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      streetAddress: json['streetAddress'] as String? ?? '',
      suburb: json['suburb'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postcode: json['postcode'] as String? ?? '',
      country: json['country'] as String? ?? '',
    );
  }
}
