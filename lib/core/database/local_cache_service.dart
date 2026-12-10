import 'dart:convert';

import 'package:drift/drift.dart';

import 'app_database.dart';

class LocalCacheService {
  final AppDatabase db;

  LocalCacheService(this.db);

  // ============================================================
  // WRITE
  // ============================================================

  Future<void> write(String key, dynamic data) async {
    await db
        .into(db.bootstrapCacheEntries)
        .insertOnConflictUpdate(
          BootstrapCacheEntriesCompanion.insert(
            cacheKey: key,
            payload: jsonEncode(data),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }

  // ============================================================
  // READ
  // ============================================================

  Future<Object?> read(String key) async {
    final query = db.select(db.bootstrapCacheEntries)
      ..where((t) => t.cacheKey.equals(key));

    final result = await query.getSingleOrNull();

    if (result == null) return null;

    return jsonDecode(result.payload) as Object?;
  }

  // ============================================================
  // DELETE SINGLE KEY
  // ============================================================

  Future<void> delete(String key) async {
    await (db.delete(
      db.bootstrapCacheEntries,
    )..where((t) => t.cacheKey.equals(key))).go();
  }

  // ============================================================
  // DELETE BY PREFIX
  // ============================================================

  Future<void> deleteByPrefix(String prefix) async {
    await (db.delete(
      db.bootstrapCacheEntries,
    )..where((t) => t.cacheKey.like('$prefix%'))).go();
  }

  // ============================================================
  // CHECK CACHE EXISTS
  // ============================================================

  Future<bool> exists(String key) async {
    final query = db.select(db.bootstrapCacheEntries)
      ..where((t) => t.cacheKey.equals(key))
      ..limit(1);

    return (await query.getSingleOrNull()) != null;
  }

  // ============================================================
  // GET CACHE UPDATE TIME
  // ============================================================

  Future<DateTime?> getUpdatedAt(String key) async {
    final query = db.select(db.bootstrapCacheEntries)
      ..where((t) => t.cacheKey.equals(key));

    final result = await query.getSingleOrNull();

    return result?.updatedAt;
  }

  // ============================================================
  // CLEAR ALL CACHE
  // ============================================================

  Future<void> clearAll() async {
    await db.delete(db.bootstrapCacheEntries).go();
  }
}
