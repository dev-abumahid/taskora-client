import 'dart:convert';

class AccDeleteResponse {
  bool? success;
  int? statusCode;
  String? message;
  AccDelete? data;
  String? timestamp;

  AccDeleteResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory AccDeleteResponse.fromRawJson(String str) =>
      AccDeleteResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AccDeleteResponse.fromJson(Map<String, dynamic> json) =>
      AccDeleteResponse(
        success: json["success"],
        statusCode: json["statusCode"],
        message: json["message"],
        data: json["data"] == null ? null : AccDelete.fromJson(json["data"]),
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

class AccDelete {
  bool? completed;

  AccDelete({this.completed});

  factory AccDelete.fromRawJson(String str) =>
      AccDelete.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AccDelete.fromJson(Map<String, dynamic> json) =>
      AccDelete(completed: json["completed"]);

  Map<String, dynamic> toJson() => {"completed": completed};
}
