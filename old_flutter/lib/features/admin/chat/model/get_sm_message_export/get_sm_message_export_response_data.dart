class GetSmMessageExportResponseData {
  final String? data;
  final String? filename;
  final String? mimeType;

  GetSmMessageExportResponseData({this.data, this.filename, this.mimeType});

  factory GetSmMessageExportResponseData.fromJson(Map<String, dynamic> json) =>
      GetSmMessageExportResponseData(
        data: json['data'],
        filename: json['filename'],
        mimeType: json['mimeType'],
      );
}
