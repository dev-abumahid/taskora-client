class PatchProfileRequest {
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? avatarUrl;
  final String? dateOfBirth;
  final String? streetAddress;
  final String? suburb;
  final String? state;
  final String? postcode;
  final String? country;

  PatchProfileRequest({
    this.firstName,
    this.lastName,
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
    final Map<String, dynamic> data = <String, dynamic>{};

    if (firstName?.trim().isNotEmpty == true) data['firstName'] = firstName;
    if (lastName?.trim().isNotEmpty == true) data['lastName'] = lastName;
    if (phone?.trim().isNotEmpty == true) data['phone'] = phone;
    if (avatarUrl?.trim().isNotEmpty == true) data['avatarUrl'] = avatarUrl;
    if (dateOfBirth?.trim().isNotEmpty == true) {
      data['dateOfBirth'] = dateOfBirth;
    }
    if (streetAddress?.trim().isNotEmpty == true) {
      data['streetAddress'] = streetAddress;
    }
    if (suburb?.trim().isNotEmpty == true) data['suburb'] = suburb;
    if (state?.trim().isNotEmpty == true) data['state'] = state;
    if (postcode?.trim().isNotEmpty == true) data['postcode'] = postcode;
    if (country?.trim().isNotEmpty == true) data['country'] = country;

    return data;
  }
}
