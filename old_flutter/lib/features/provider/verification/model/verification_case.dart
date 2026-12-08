class VerificationStepFile {
  final String? fileUrl;
  final String? label;
  final String? frontUrl;
  final String? backUrl;
  final String? passportFileUrl;
  final String? vevoFileUrl;

  VerificationStepFile({
    this.fileUrl,
    this.label,
    this.frontUrl,
    this.backUrl,
    this.passportFileUrl,
    this.vevoFileUrl,
  });

  factory VerificationStepFile.fromJson(Map<String, dynamic>? json) {
    if (json == null) return VerificationStepFile();

    final rawUrl = json['fileUrl']?.toString();
    final rawLabel = json['label']?.toString()?.toLowerCase();

    // Dynamically assign directional URLs based on label if direct keys aren't present
    final parsedFrontUrl =
        json['frontUrl']?.toString() ?? (rawLabel == 'front' ? rawUrl : null);
    final parsedBackUrl =
        json['backUrl']?.toString() ?? (rawLabel == 'back' ? rawUrl : null);
    final parsedPassportUrl =
        json['passportFileUrl']?.toString() ??
        (rawLabel == 'passport' ? rawUrl : null);
    final parsedVevoUrl =
        json['vevoFileUrl']?.toString() ?? (rawLabel == 'vevo' ? rawUrl : null);

    return VerificationStepFile(
      fileUrl: rawUrl,
      label: json['label']?.toString(),
      frontUrl: parsedFrontUrl,
      backUrl: parsedBackUrl,
      passportFileUrl: parsedPassportUrl,
      vevoFileUrl: parsedVevoUrl,
    );
  }
}

class SelfieSession {
  final String sessionUrl;

  const SelfieSession({required this.sessionUrl});

  factory SelfieSession.fromJson(Map<String, dynamic> json) =>
      SelfieSession(sessionUrl: json['url']?.toString() ?? '');
}

class VerificationStep {
  final String? id;
  final String stepType;
  final String status;
  final String? abn;
  final String? identityType;
  final String? rightToWorkStatus;
  final String? citizenDocumentType;
  final String? policeRefNo;
  final String? selfieVendorSessionId;
  final String? rejectionReason;
  final String? rejectionNote;
  final VerificationStepFile? file;
  final List<VerificationStepFile> files;

  VerificationStep({
    this.id,
    required this.stepType,
    required this.status,
    this.abn,
    this.identityType,
    this.rightToWorkStatus,
    this.citizenDocumentType,
    this.policeRefNo,
    this.selfieVendorSessionId,
    this.rejectionReason,
    this.rejectionNote,
    this.file,
    this.files = const [],
  });

  factory VerificationStep.fromJson(Map<String, dynamic> json) {
    // 1. Parse raw `files` array
    final rawFilesList = json['files'] as List?;
    final parsedFiles = rawFilesList != null
        ? rawFilesList
              .whereType<Map<String, dynamic>>()
              .map((e) => VerificationStepFile.fromJson(e))
              .toList()
        : <VerificationStepFile>[];

    // 2. Parse legacy/single `file` object if it exists directly
    VerificationStepFile? parsedFile;
    if (json['file'] != null && json['file'] is Map<String, dynamic>) {
      parsedFile = VerificationStepFile.fromJson(
        json['file'] as Map<String, dynamic>,
      );
    }

    // 3. Fallback aggregate object for legacy `step.file` usage when given a `files` array
    if (parsedFile == null && parsedFiles.isNotEmpty) {
      String? fileUrl;
      String? frontUrl;
      String? backUrl;
      String? passportFileUrl;
      String? vevoFileUrl;

      for (final item in parsedFiles) {
        fileUrl ??= item.fileUrl;
        frontUrl ??= item.frontUrl;
        backUrl ??= item.backUrl;
        passportFileUrl ??= item.passportFileUrl;
        vevoFileUrl ??= item.vevoFileUrl;
      }

      parsedFile = VerificationStepFile(
        fileUrl: fileUrl,
        frontUrl: frontUrl,
        backUrl: backUrl,
        passportFileUrl: passportFileUrl,
        vevoFileUrl: vevoFileUrl,
      );
    }

    return VerificationStep(
      id: json['id']?.toString(),
      stepType: json['stepType']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      abn: json['abn']?.toString(),
      identityType: json['identityType']?.toString(),
      rightToWorkStatus: json['rightToWorkStatus']?.toString(),
      citizenDocumentType: json['citizenDocumentType']?.toString(),
      policeRefNo: json['policeRefNo']?.toString(),
      selfieVendorSessionId: json['selfieVendorSessionId']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      rejectionNote: json['rejectionNote']?.toString(),
      file: parsedFile,
      files: parsedFiles,
    );
  }

  /// Direct getters checking labeled files first, falling back to legacy single file
  String? get frontUrl =>
      files
          .firstWhere(
            (f) => f.label?.toLowerCase() == 'front',
            orElse: () => VerificationStepFile(),
          )
          .fileUrl ??
      file?.frontUrl ??
      file?.fileUrl;

  String? get backUrl =>
      files
          .firstWhere(
            (f) => f.label?.toLowerCase() == 'back',
            orElse: () => VerificationStepFile(),
          )
          .fileUrl ??
      file?.backUrl;

  bool get isSubmitted => status == 'submitted' || status == 'approved';
}

class VerificationCase {
  final String status;
  final List<VerificationStep> steps;

  VerificationCase({required this.status, required this.steps});

  factory VerificationCase.fromJson(Map<String, dynamic> json) {
    final src = json['case'] is Map<String, dynamic>
        ? json['case'] as Map<String, dynamic>
        : (json['data'] is Map<String, dynamic>
              ? json['data'] as Map<String, dynamic>
              : json);

    return VerificationCase(
      status: src['status']?.toString() ?? 'pending',
      steps: (src['steps'] as List? ?? [])
          .map((e) => VerificationStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  VerificationStep? stepOf(String type) {
    try {
      return steps.firstWhere((s) => s.stepType == type);
    } catch (_) {
      return null;
    }
  }
}
