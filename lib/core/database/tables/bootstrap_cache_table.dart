import 'package:drift/drift.dart';

/// JSON documents used by bootstrap and reference caches.
///
/// Keeping the payload as JSON allows the cache to remain independent from
/// feature models while still being queryable and persisted by Drift.
class BootstrapCacheEntries extends Table {
  TextColumn get cacheKey => text()();

  TextColumn get payload => text()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}
