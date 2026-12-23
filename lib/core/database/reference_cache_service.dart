import 'cache_key_builder.dart';
import 'local_cache_service.dart';

/// Cache used by reference fields and catalog lookups.
///
/// A cache miss calls [load], stores the JSON-safe result, and returns it.
/// Concurrent requests for the same key share one future, so opening several
/// forms at once cannot trigger duplicate API requests.
class ReferenceCacheService {
  final LocalCacheService cache;
  final Map<String, Future<Object?>> _inFlight = {};

  ReferenceCacheService(this.cache);

  String key({
    required String resource,
    String userId = 'anonymous',
    String tenantId = 'default',
  }) => CacheKeyBuilder.scoped(
    userId: userId,
    tenantId: tenantId,
    feature: 'reference',
    resource: resource,
  );

  Future<T> getOrFetch<T>({
    required String key,
    required Future<T> Function() load,
    required Object? Function(T value) encode,
    required T Function(Object? value) decode,
  }) async {
    final cached = await cache.read(key);
    if (cached != null) return decode(cached);

    final existing = _inFlight[key];
    if (existing != null) return decode(await existing);

    final request = load().then<Object?>((value) async {
      final encoded = encode(value);
      await cache.write(key, encoded);
      return encoded;
    });
    _inFlight[key] = request;
    try {
      return decode(await request);
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<void> invalidate(String key) => cache.delete(key);

  Future<void> invalidateResource({
    required String resourcePrefix,
    String userId = 'anonymous',
    String tenantId = 'default',
  }) => cache.deleteByPrefix(
    CacheKeyBuilder.scopedPrefix(
      userId: userId,
      tenantId: tenantId,
      feature: 'reference',
    ) +
        resourcePrefix,
  );
}
