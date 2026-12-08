class PatchReportRequest {
  final String id;
  final String dismissedRsason;
  final String status;

  const PatchReportRequest({
    required this.id,
    required this.status,
    required this.dismissedRsason,
  });

  Map<String, dynamic> toJson() {
    return {'status': status, 'dismissedReason': dismissedRsason};
  }
}
