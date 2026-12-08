class GetContractPdfResponse {
  final bool success;
  final int statusCode;
  final String message;
  final ContractPdfData data;
  final String timestamp;

  const GetContractPdfResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory GetContractPdfResponse.fromJson(Map<String, dynamic> json) {
    return GetContractPdfResponse(
      success: json['success'] as bool? ?? false,
      statusCode: json['statusCode'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: ContractPdfData.fromJson(json['data'] as Map<String, dynamic>),
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}

class ContractPdfData {
  final String filename;
  final String mimeType;
  final String pdfBase64;

  const ContractPdfData({
    required this.filename,
    required this.mimeType,
    required this.pdfBase64,
  });

  factory ContractPdfData.fromJson(Map<String, dynamic> json) {
    return ContractPdfData(
      filename: json['filename'] as String? ?? '',
      mimeType: json['mimeType'] as String? ?? '',
      pdfBase64: json['data'] as String? ?? '',
    );
  }
}
