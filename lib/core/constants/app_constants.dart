/// Application-wide constants for validation, media limits, and storage keys.
abstract final class AppConstants {
  static const String appName = 'FEEDBACKLY';
  static const String appTagline = 'Smart User Feedback & Bug Reporting';

  // Validation limits
  static const int minDescriptionLength = 20;
  static const int maxDescriptionLength = 2000;
  static const int minTitleLength = 4;
  static const int maxTitleLength = 120;

  // Media constraints
  static const int maxMediaAttachments = 8;
  static const int maxImageSizeBytes = 15 * 1024 * 1024; // 15 MB
  static const int maxVideoSizeBytes = 60 * 1024 * 1024; // 60 MB
  static const List<String> allowedImageExtensions = [
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
    '.heic',
  ];
  static const List<String> allowedVideoExtensions = [
    '.mp4',
    '.mov',
    '.m4v',
    '.webm',
  ];

  // Secure storage keys (never store secrets, only owner binding & metadata)
  static const String boundOwnerUidKey = 'feedbackly_bound_owner_uid';
  static const String boundOwnerEmailKey = 'feedbackly_bound_owner_email';
  static const String lastExportTimestampKey = 'feedbackly_last_export_iso';
  static const String lastExportPathKey = 'feedbackly_last_export_path';

  // Database & directories
  static const String databaseFileName = 'feedbackly.sqlite';
  static const String mediaDirectoryName = 'feedbackly_media';
  static const String exportsDirectoryName = 'feedbackly_exports';

  // Pagination
  static const int dashboardPageSize = 15;
}
