import 'dart:convert';

class BillingCustomerResponse {
  bool? success;
  int? statusCode;
  String? message;
  BillingCustomer? data;
  String? timestamp;

  BillingCustomerResponse({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.timestamp,
  });

  factory BillingCustomerResponse.fromRawJson(String str) =>
      BillingCustomerResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BillingCustomerResponse.fromJson(Map<String, dynamic> json) =>
      BillingCustomerResponse(
        success: json["success"],
        statusCode: json["statusCode"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : BillingCustomer.fromJson(json["data"]),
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

class BillingCustomer {
  String? customerId;
  String? email;
  String? name;
  bool? hasDefaultPaymentMethod;

  BillingCustomer({
    this.customerId,
    this.email,
    this.name,
    this.hasDefaultPaymentMethod,
  });

  factory BillingCustomer.fromRawJson(String str) =>
      BillingCustomer.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BillingCustomer.fromJson(Map<String, dynamic> json) =>
      BillingCustomer(
        customerId: json["customer_id"],
        email: json["email"],
        name: json["name"],
        hasDefaultPaymentMethod: json["hasDefaultPaymentMethod"],
      );

  Map<String, dynamic> toJson() => {
    "customer_id": customerId,
    "email": email,
    "name": name,
    "hasDefaultPaymentMethod": hasDefaultPaymentMethod,
  };
}
