class PatchJobStatusRequest {
  final String jobId;
  final String status;

  PatchJobStatusRequest({required this.jobId, required this.status});

  Map<String, dynamic> toJson() {
    return {'status': status};
  }
}
