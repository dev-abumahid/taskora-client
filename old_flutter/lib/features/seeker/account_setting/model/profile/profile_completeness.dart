import 'dart:convert';

class ProfileCompleteness {
  bool? success;
  int? statusCode;
  String? message;
  Data? data;
  String? timestamp;

  ProfileCompleteness({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory ProfileCompleteness.fromRawJson(String str) =>
      ProfileCompleteness.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ProfileCompleteness.fromJson(Map<String, dynamic> json) =>
      ProfileCompleteness(
        success: json["success"],
        statusCode: json["statusCode"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        timestamp: json["timestamp"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "statusCode": statusCode,
    "message": message,
    "data": data?.toJson(),
    "timestamp": timestamp,
  };
}

class Data {
  bool? completed;
  bool? phoneVerified;
  String? profile;

  Data({this.completed, this.phoneVerified, this.profile});

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    completed: json["completed"],
    phoneVerified: json["phoneVerified"],
    profile: json["profile"],
  );

  Map<String, dynamic> toJson() => {
    "completed": completed,
    "phoneVerified": phoneVerified,
    "profile": profile,
  };
}
