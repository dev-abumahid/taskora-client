class GetProfileResponseData {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? dateOfBirth;
  final String? streetAddress;
  final String? suburb;
  final String? state;
  final String? postcode;
  final String? country;
  final bool? phoneVerified;
  final bool? locked;

  GetProfileResponseData({
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.avatarUrl,
    this.dateOfBirth,
    this.streetAddress,
    this.suburb,
    this.state,
    this.postcode,
    this.country,
    this.phoneVerified,
    this.locked,
  });

  factory GetProfileResponseData.fromJson(Map<String, dynamic> json) {
    return GetProfileResponseData(
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      phone: json['phone'],
      avatarUrl: json['avatarUrl'],
      dateOfBirth: json['date_of_birth'] ?? json['dateOfBirth'],
      streetAddress: json['streetAddress'],
      suburb: json['suburb'],
      state: json['state'],
      postcode: json['postcode'],
      country: json['country'],
      phoneVerified: json['phoneVerified'],
      locked: json['locked'],
    );
  }

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'avatarUrl': avatarUrl,
    'dateOfBirth': dateOfBirth,
    'streetAddress': streetAddress,
    'suburb': suburb,
    'state': state,
    'postcode': postcode,
    'country': country,
    'phoneVerified': phoneVerified,
    'locked': locked,
  };
}
