/// Request model used when submitting booking-related verification steps.

class SubmitBusinessRequest {
  final String abn;

  const SubmitBusinessRequest({required this.abn});

  Map<String, dynamic> toJson() => {'abn': abn};
}

class SubmitIdentityRequest {
  // 'DRIVING_LICENSE' | 'PASSPORT'
  final String identityType;

  const SubmitIdentityRequest({required this.identityType});

  Map<String, dynamic> toJson() => {'identityType': identityType};
}

class SubmitSelfieRequest {
  final String selfieVendorSessionId;

  const SubmitSelfieRequest({required this.selfieVendorSessionId});

  Map<String, dynamic> toJson() => {
    'selfieVendorSessionId': selfieVendorSessionId,
  };
}

class SubmitRightToWorkRequest {
  // 'CITIZEN_PR' | 'VISA'
  final String rightToWorkStatus;

  const SubmitRightToWorkRequest({required this.rightToWorkStatus});

  Map<String, dynamic> toJson() => {'rightToWorkStatus': rightToWorkStatus};
}

class SubmitPoliceCheckRequest {
  final String policeRefNo;

  const SubmitPoliceCheckRequest({required this.policeRefNo});

  Map<String, dynamic> toJson() => {'policeRefNo': policeRefNo};
}

class AttachFileRequest {
  // 'BUSINESS' | 'IDENTITY' | 'SELFIE' | 'RIGHT_TO_WORK' | 'POLICE_CHECK'
  final String stepType;
  final String fileUrl;

  const AttachFileRequest({required this.stepType, required this.fileUrl});

  Map<String, dynamic> toJson() => {'url': fileUrl};
}
