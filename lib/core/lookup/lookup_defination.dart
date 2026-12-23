typedef LookupListFetcher<T> = Future<List<T>> Function();

typedef LookupDetailFetcher<T> = Future<T?> Function(Object id);

typedef LookupIdSelector<T> = Object Function(T item);

class LookupDefinition<T> {
  const LookupDefinition({
    required this.key,
    required this.fetchAll,
    required this.idOf,
    this.fetchById,
    this.cacheDuration = const Duration(minutes: 30),
  });

  /// Unique lookup key, e.g. customers, countries.
  final String key;

  /// Fetch all lookup records.
  final LookupListFetcher<T> fetchAll;

  /// Extract the unique ID from an item.
  final LookupIdSelector<T> idOf;

  /// Optional API to fetch one record by ID.
  final LookupDetailFetcher<T>? fetchById;

  /// Cache expiration duration.
  final Duration cacheDuration;
}
