import 'package:drift/drift.dart';

import '../../models/feedback_bundle.dart';
import '../../models/feedback_model.dart';
import '../app_database.dart';
import '../tables/feedback_table.dart';
import '../tables/media_table.dart';
import '../tables/users_table.dart';

part 'feedback_dao.g.dart';

/// Data Access Object for `feedback` queries, statistics, search, and deletions.
@DriftAccessor(tables: [FeedbackEntries, Users, MediaEntries])
class FeedbackDao extends DatabaseAccessor<AppDatabase>
    with _$FeedbackDaoMixin {
  FeedbackDao(super.db);

  Future<int> insertFeedback(FeedbackEntriesCompanion entry) {
    return into(feedbackEntries).insert(entry);
  }

  Future<FeedbackRow?> findById(int id) {
    return (select(feedbackEntries)..where((f) => f.id.equals(id)))
        .getSingleOrNull();
  }

  Future<FeedbackRow?> findByUid(String feedbackUid) {
    return (select(feedbackEntries)
          ..where((f) => f.feedbackUid.equals(feedbackUid)))
        .getSingleOrNull();
  }

  Future<List<FeedbackRow>> fetchPaged({
    String? categoryFilter,
    String? searchQuery,
    int limit = 15,
    int offset = 0,
  }) {
    final query = select(feedbackEntries);

    if (categoryFilter != null && categoryFilter.isNotEmpty) {
      query.where((f) => f.category.equals(categoryFilter));
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final pattern = '%${searchQuery.trim().toLowerCase()}%';
      query.where(
        (f) =>
            f.feedbackUid.lower().like(pattern) |
            f.title.lower().like(pattern) |
            f.description.lower().like(pattern) |
            f.category.lower().like(pattern),
      );
    }

    query
      ..orderBy([
        (f) => OrderingTerm(expression: f.createdAt, mode: OrderingMode.desc),
        (f) => OrderingTerm(expression: f.id, mode: OrderingMode.desc),
      ])
      ..limit(limit, offset: offset);

    return query.get();
  }

  Future<List<FeedbackRow>> fetchAllOrdered() {
    return (select(feedbackEntries)
          ..orderBy([
            (f) =>
                OrderingTerm(expression: f.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<DashboardStats> fetchStats() async {
    final rows = await select(feedbackEntries).get();
    var bugs = 0;
    var features = 0;
    var critical = 0;

    for (final row in rows) {
      if (row.category == FeedbackCategory.bugReport.label) {
        bugs++;
      } else if (row.category == FeedbackCategory.featureRequest.label) {
        features++;
      }
      if (row.severity == FeedbackSeverity.critical.label) {
        critical++;
      }
    }

    return DashboardStats(
      totalCount: rows.length,
      bugReportCount: bugs,
      featureRequestCount: features,
      criticalCount: critical,
    );
  }

  Future<int> deleteById(int id) {
    return (delete(feedbackEntries)..where((f) => f.id.equals(id))).go();
  }

  Future<int> countAll() async {
    final countExp = feedbackEntries.id.count();
    final query = selectOnly(feedbackEntries)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }
}
