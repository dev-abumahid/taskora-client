class ReferralReportResponseModel {
  final String filename;
  final String mimeType;
  final String contentBase64;
  final int rowCount;

  ReferralReportResponseModel({
    required this.filename,
    required this.mimeType,
    required this.contentBase64,
    required this.rowCount,
  });

  factory ReferralReportResponseModel.fromJson(Map<String, dynamic> json) {
    return ReferralReportResponseModel(
      filename: json['filename'] as String? ?? 'referral-report.csv',
      mimeType: json['mimeType'] as String? ?? 'text/csv',
      contentBase64: json['contentBase64'] as String? ?? '',
      rowCount: (json['rowCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'mimeType': mimeType,
      'contentBase64': contentBase64,
      'rowCount': rowCount,
    };
  }
}
