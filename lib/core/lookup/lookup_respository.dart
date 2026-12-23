import 'dart:convert';

typedef LookupFetcher =
    Future<List<Map<String, dynamic>>> Function(
      String endpoint, {
      Map<String, dynamic>? query,
    });

class LookupRepository {
  LookupRepository({required this.fetcher, this.cacheScope = ''});

  final LookupFetcher fetcher;

  // Include tenant/user scope when lookup data differs by account.
  final String cacheScope;

  final Map<String, _LookupEntry> _cache = {};
  final Map<String, Future<List<Map<String, dynamic>>>> _pending = {};

  Future<List<Map<String, dynamic>>> load({
    required String endpoint,
    Map<String, dynamic>? query,
    Duration cacheDuration = const Duration(minutes: 30),
    bool useCache = true,
    bool forceRefresh = false,
  }) async {
    final normalizedQuery = query ?? {};
    final queryJson = jsonEncode(
      Map.fromEntries(
        normalizedQuery.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key)),
      ),
    );

    final key = '$cacheScope::$endpoint::$queryJson';

    final cached = _cache[key];

    if (useCache && !forceRefresh && cached != null) {
      if (DateTime.now().isBefore(cached.expiresAt)) {
        return cached.data;
      }
    }

    // Reuse an already-running request.
    if (!forceRefresh && _pending.containsKey(key)) {
      return _pending[key]!;
    }

    final request = fetcher(endpoint, query: normalizedQuery);

    _pending[key] = request;

    try {
      final result = await request;

      if (useCache) {
        _cache[key] = _LookupEntry(
          data: result,
          expiresAt: DateTime.now().add(cacheDuration),
        );
      }

      return result;
    } finally {
      if (identical(_pending[key], request)) {
        _pending.remove(key);
      }
    }
  }

  void invalidate({required String endpoint, Map<String, dynamic>? query}) {
    if (query == null) {
      _cache.removeWhere(
        (key, _) => key.startsWith('$cacheScope::$endpoint::'),
      );
      return;
    }

    final queryJson = jsonEncode(
      Map.fromEntries(
        query.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      ),
    );

    _cache.remove('$cacheScope::$endpoint::$queryJson');
  }

  void clear() {
    _cache.clear();
  }
}

class _LookupEntry {
  const _LookupEntry({required this.data, required this.expiresAt});

  final List<Map<String, dynamic>> data;
  final DateTime expiresAt;
}
