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
    if (firstName != null) data['firstName'] = firstName;
    if (lastName != null) data['lastName'] = lastName;
    if (phone != null) data['phone'] = phone;
    if (avatarUrl != null) data['avatarUrl'] = avatarUrl;
    if (dateOfBirth != null) data['dateOfBirth'] = dateOfBirth;
    if (streetAddress != null) data['streetAddress'] = streetAddress;
    if (suburb != null) data['suburb'] = suburb;
    if (state != null) data['state'] = state;
    if (postcode != null) data['postcode'] = postcode;
    if (country != null) data['country'] = country;
    return data;
  }
}
