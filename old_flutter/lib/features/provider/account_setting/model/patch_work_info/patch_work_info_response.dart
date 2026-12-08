class PatchWorkInfoResponse {
  final bool? success;
  final int? statusCode;
  final String? message;

  PatchWorkInfoResponse({this.success, this.statusCode, this.message});

  factory PatchWorkInfoResponse.fromJson(Map<String, dynamic> json) {
    return PatchWorkInfoResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
    );
  }
}
