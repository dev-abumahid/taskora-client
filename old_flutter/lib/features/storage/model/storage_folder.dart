/// Allowed folder prefixes inside the Azure Blob container.
enum StorageFolder {
  jobs,
  profile,
  categories,
  verification,
  conversations,
  refundRequests,
  warningThreads,
  reports,
  support;

  /// The raw string value sent to the backend API.
  String get value {
    switch (this) {
      case StorageFolder.jobs:
        return 'jobs';
      case StorageFolder.profile:
        return 'profile';
      case StorageFolder.categories:
        return 'categories';
      case StorageFolder.verification:
        return 'verification';
      case StorageFolder.conversations:
        return 'conversations';
      case StorageFolder.refundRequests:
        return 'refund-requests';
      case StorageFolder.warningThreads:
        return 'warning-threads';
      case StorageFolder.reports:
        return 'reports';
      case StorageFolder.support:
        return 'support';
    }
  }

  static StorageFolder fromValue(String value) {
    return StorageFolder.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError('Unknown StorageFolder value: $value'),
    );
  }
}
