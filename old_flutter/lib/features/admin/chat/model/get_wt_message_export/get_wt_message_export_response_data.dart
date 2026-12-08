class GetWtMessageExportResponseData {
  final String? data;
  final String? filename;
  final String? mimeType;

  GetWtMessageExportResponseData({this.data, this.filename, this.mimeType});

  factory GetWtMessageExportResponseData.fromJson(Map<String, dynamic> json) =>
      GetWtMessageExportResponseData(
        data: json['data'],
        filename: json['filename'],
        mimeType: json['mimeType'],
      );
}
