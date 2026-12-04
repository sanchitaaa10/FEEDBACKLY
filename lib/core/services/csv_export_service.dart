import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/feedback_bundle.dart';
import '../constants/app_constants.dart';
import '../errors/failures.dart';
import '../utils/app_logger.dart';
import '../utils/formatters.dart';

/// Generates RFC-4180 compliant UTF-8 CSV exports and saves them to accessible storage.
abstract class CsvExportService {
  String buildCsvContent({
    required List<FeedbackBundle> records,
    required String deviceOwner,
  });

  Future<ExportResult> exportToCsv({
    required List<FeedbackBundle> records,
    required String deviceOwner,
    DateTime? now,
  });

  Future<void> shareCsvFile(String filePath);
}

class LocalCsvExportService implements CsvExportService {
  LocalCsvExportService({
    Future<Directory> Function()? customExportDirectoryProvider,
  }) : _customExportDirectoryProvider = customExportDirectoryProvider;

  final Future<Directory> Function()? _customExportDirectoryProvider;

  static const List<String> headers = [
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
    'Feedback ID',
    'Feedback Title',
    'Category',
    'Severity',
    'Reproducibility',
    'User Name',
    'User Email',
    'User Phone',
    'Organization',
    'Role / Designation',
    'Device Model',
    'Operating System',
    'OS Version',
    'App Version',
    'Description',
    'Expected Result',
    'Actual Result',
    'Reproduction Steps',
    'Media Links',
    'Submission Date',
  ];

  @override
  String buildCsvContent({
    required List<FeedbackBundle> records,
    required String deviceOwner,
  }) {
    final rows = <List<dynamic>>[headers];

    for (final bundle in records) {
      final user = bundle.user;
      final fb = bundle.feedback;
      final mediaLinks = bundle.media.isEmpty
          ? 'None'
          : bundle.media
              .map((m) => '${m.mediaType.value}: ${m.filePath}')
              .join(' | ');

      final userDetailsSummary = [
        user.name,
        user.email,
        user.phone,
        if (user.organization != null && user.organization!.trim().isNotEmpty)
          user.organization!.trim(),
        if (user.designation != null && user.designation!.trim().isNotEmpty)
          user.designation!.trim(),
      ].join(' | ');

      final bugIssueSummary =
          '[${fb.severity.label}] (${fb.category.label} · ${fb.reproducibility.label}) ${fb.title}';

      final userDeviceSummary =
          '${fb.deviceModel} · ${fb.operatingSystem} ${fb.osVersion} · App ${fb.appVersion}';

      final descriptionAndMedia = [
        fb.description,
        if (fb.expectedResult.trim().isNotEmpty)
          'Expected: ${fb.expectedResult.trim()}',
        if (fb.actualResult.trim().isNotEmpty)
          'Actual: ${fb.actualResult.trim()}',
        if (fb.reproductionSteps.trim().isNotEmpty)
          'Steps: ${fb.reproductionSteps.trim()}',
        'Media: $mediaLinks',
      ].join('\n');

      rows.add([
        deviceOwner,
        userDetailsSummary,
        bugIssueSummary,
        userDeviceSummary,
        descriptionAndMedia,
        fb.feedbackUid,
        fb.title,
        fb.category.label,
        fb.severity.label,
        fb.reproducibility.label,
        user.name,
        user.email,
        user.phone,
        user.organization ?? '',
        user.designation ?? '',
        fb.deviceModel,
        fb.operatingSystem,
        fb.osVersion,
        fb.appVersion,
        fb.description,
        fb.expectedResult,
        fb.actualResult,
        fb.reproductionSteps,
        mediaLinks,
        Formatters.formatCsvDate(fb.createdAt),
      ]);
    }

    return Csv().encode(rows);
  }

  Future<(Directory, String)> _resolveExportDirectory() async {
    if (_customExportDirectoryProvider != null) {
      final dir = await _customExportDirectoryProvider();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return (dir, dir.path);
    }

    if (Platform.isAndroid) {
      // Attempt device Downloads folder first where scoped storage allows it.
      final candidates = <Directory>[
        Directory('/storage/emulated/0/Download/FEEDBACKLY'),
      ];
      final externalDownloads = await getExternalStorageDirectories(
        type: StorageDirectory.downloads,
      );
      if (externalDownloads != null && externalDownloads.isNotEmpty) {
        candidates.add(externalDownloads.first);
      }
      final docs = await getApplicationDocumentsDirectory();
      candidates.add(Directory(p.join(docs.path, AppConstants.exportsDirectoryName)));

      for (final dir in candidates) {
        try {
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }
          final probe = File(p.join(dir.path, '.probe'));
          await probe.writeAsString('ok');
          await probe.delete();
          final description = dir.path.contains('/Download')
              ? 'Device Downloads (${dir.path})'
              : 'App Storage (${dir.path})';
          return (dir, description);
        } catch (_) {
          continue;
        }
      }
    }

    if (Platform.isIOS) {
      // Exposed in the iOS Files app via UIFileSharingEnabled in Info.plist.
      final docs = await getApplicationDocumentsDirectory();
      final exportDir = Directory(p.join(docs.path, AppConstants.exportsDirectoryName));
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      return (exportDir, 'Files App · On My iPhone > FEEDBACKLY');
    }

    final downloads = await getDownloadsDirectory();
    if (downloads != null) {
      if (!await downloads.exists()) {
        await downloads.create(recursive: true);
      }
      return (downloads, downloads.path);
    }

    final docs = await getApplicationDocumentsDirectory();
    final fallback = Directory(p.join(docs.path, AppConstants.exportsDirectoryName));
    if (!await fallback.exists()) {
      await fallback.create(recursive: true);
    }
    return (fallback, fallback.path);
  }

  @override
  Future<ExportResult> exportToCsv({
    required List<FeedbackBundle> records,
    required String deviceOwner,
    DateTime? now,
  }) async {
    if (records.isEmpty) {
      throw const ExportFailure('No feedback records are available to export.');
    }

    try {
      final timestamp = now ?? DateTime.now();
      final fileName =
          'feedback_export_${Formatters.formatExportTimestamp(timestamp)}.csv';
      final csvContent = buildCsvContent(
        records: records,
        deviceOwner: deviceOwner,
      );

      final (directory, locationDescription) = await _resolveExportDirectory();
      final file = File(p.join(directory.path, fileName));
      await file.writeAsBytes(utf8.encode(csvContent), flush: true);

      AppLogger.info(
        'CsvExportService',
        'Exported ${records.length} records to $fileName',
      );

      return ExportResult(
        filePath: file.path,
        fileName: fileName,
        recordCount: records.length,
        exportedAt: timestamp.toUtc(),
        locationDescription: locationDescription,
      );
    } catch (e) {
      if (e is ExportFailure) rethrow;
      AppLogger.error('CsvExportService', 'CSV export failed', e);
      throw const ExportFailure(
        'Failed writing CSV export file. Check device storage availability.',
      );
    }
  }

  @override
  Future<void> shareCsvFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw const ExportFailure('Exported CSV file could not be found to share.');
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'text/csv')],
        subject: 'FEEDBACKLY Export (${p.basename(filePath)})',
        text: 'Collected user feedback and bug reports exported from FEEDBACKLY.',
      ),
    );
  }
}
