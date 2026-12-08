class VerificationSubmissionListItem {
  final String id;
  final String? name;
  final String? submissionDate;
  final List<String> categories;

  VerificationSubmissionListItem({
    required this.id,
    this.name,
    this.submissionDate,
    required this.categories,
  });

  factory VerificationSubmissionListItem.fromJson(Map<String, dynamic> json) {
    return VerificationSubmissionListItem(
      id: json['id'] as String? ?? '',
      name: json['name']?.toString(),
      submissionDate: json['submissionDate'],
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class VerificationCase {
  final String status;
  final List<VerificationStep> steps;

  VerificationCase({required this.status, required this.steps});

  factory VerificationCase.fromJson(Map<String, dynamic> json) {
    return VerificationCase(
      status: json['status'] as String? ?? '',
      steps:
          (json['steps'] as List<dynamic>?)
              ?.map((e) => VerificationStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class VerificationStep {
  final String id;
  final String stepType;
  final String status;
  final int? abn;
  final String? identityType;
  final String? idNumber;
  final String? rightToWorkStatus;
  final String? policeRefNo;
  final String? rejectionReason;
  final String? rejectionNote;
  final String? citizenDocumentType;
  final VerificationFile? file;
  final List<VerificationFile>? files;

  VerificationStep({
    required this.id,
    required this.stepType,
    required this.status,
    this.abn,
    this.identityType,
    this.idNumber,
    this.rightToWorkStatus,
    this.policeRefNo,
    this.rejectionReason,
    this.rejectionNote,
    this.citizenDocumentType,
    this.file,
    this.files,
  });

  factory VerificationStep.fromJson(Map<String, dynamic> json) {
    return VerificationStep(
      id: json['id'] as String? ?? '',
      stepType: json['stepType'] as String? ?? '',
      status: json['status'] as String? ?? '',
      abn: json['abn'] is int
          ? json['abn'] as int
          : int.tryParse(json['abn']?.toString() ?? ''),
      identityType: json['identityType']?.toString(),
      idNumber: json['idNumber']?.toString(),
      rightToWorkStatus: json['rightToWorkStatus']?.toString(),
      policeRefNo: json['policeRefNo']?.toString(),
      rejectionNote: json['rejectionNote']?.toString(),
      citizenDocumentType: json['citizenDocumentType']?.toString(),
      file: json['file'] != null
          ? VerificationFile.fromJson(json['file'] as Map<String, dynamic>)
          : null,
      files: (json['files'] as List<dynamic>?)
          ?.map((e) => VerificationFile.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class VerificationFile {
  final String fileUrl;
  final String? label;

  // also handle when they are mapped as passportFileUrl or vevoFileUrl in the backend
  final String? passportFileUrl;
  final String? vevoFileUrl;

  VerificationFile({
    required this.fileUrl,
    this.label,
    this.passportFileUrl,
    this.vevoFileUrl,
  });

  factory VerificationFile.fromJson(Map<String, dynamic> json) {
    return VerificationFile(
      fileUrl: json['fileUrl'] as String? ?? '',
      label: json['label']?.toString(),
      passportFileUrl: json['passportFileUrl']?.toString(),
      vevoFileUrl: json['vevoFileUrl']?.toString(),
    );
  }
}
