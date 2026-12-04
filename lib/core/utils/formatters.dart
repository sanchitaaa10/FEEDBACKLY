import 'package:intl/intl.dart';

/// Human-friendly formatting helpers for dates, file sizes, and IDs.
abstract final class Formatters {
  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _dateTime = DateFormat('MMM d, yyyy · h:mm a');
  static final DateFormat _exportStamp = DateFormat('yyyyMMdd_HHmmss');
  static final DateFormat _isoCsv = DateFormat('yyyy-MM-dd HH:mm:ss');

  static String formatShortDate(DateTime dt) => _shortDate.format(dt.toLocal());

  static String formatDateTime(DateTime dt) => _dateTime.format(dt.toLocal());

  static String formatExportTimestamp(DateTime dt) =>
      _exportStamp.format(dt.toLocal());

  static String formatCsvDate(DateTime dt) => _isoCsv.format(dt.toLocal());

  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(2)} MB';
  }

  static String buildFeedbackUid(String uuidSeed) {
    final compact = uuidSeed.replaceAll('-', '').toUpperCase();
    final suffix = compact.length >= 6 ? compact.substring(0, 6) : compact;
    return 'FB-$suffix';
  }
}
