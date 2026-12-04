import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/media_table.dart';

part 'media_dao.g.dart';

/// Data Access Object for `media` attachment metadata records.
@DriftAccessor(tables: [MediaEntries])
class MediaDao extends DatabaseAccessor<AppDatabase> with _$MediaDaoMixin {
  MediaDao(super.db);

  Future<void> insertAll(List<MediaEntriesCompanion> entries) async {
    if (entries.isEmpty) return;
    await batch((b) {
      b.insertAll(mediaEntries, entries);
    });
  }

  Future<List<MediaRow>> findByFeedbackId(int feedbackId) {
    return (select(mediaEntries)
          ..where((m) => m.feedbackId.equals(feedbackId))
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();
  }

  Future<Map<int, int>> countByFeedbackIds(List<int> feedbackIds) async {
    if (feedbackIds.isEmpty) return {};
    final rows = await (select(mediaEntries)
          ..where((m) => m.feedbackId.isIn(feedbackIds)))
        .get();
    final counts = <int, int>{};
    for (final row in rows) {
      counts[row.feedbackId] = (counts[row.feedbackId] ?? 0) + 1;
    }
    return counts;
  }

  Future<List<MediaRow>> fetchAllMedia() => select(mediaEntries).get();

  Future<int> deleteByFeedbackId(int feedbackId) {
    return (delete(mediaEntries)
          ..where((m) => m.feedbackId.equals(feedbackId)))
        .go();
  }
}
