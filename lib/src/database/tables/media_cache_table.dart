import 'package:drift/drift.dart';

/// Tracks locally cached offline images/PDFs with LRU timestamps and outbox pin
/// flags so files needed by pending uploads are protected from eviction.
class MediaCacheEntries extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get localPath => text()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get lastAccessedAtMs => integer()();
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
