class CacheKeyBuilder {
  CacheKeyBuilder._();

  static String scoped({
    required String userId,
    required String tenantId,
    required String feature,
    required String resource,
  }) {
    return '$feature:$userId:$tenantId:$resource';
  }

  static String scopedPrefix({
    required String userId,
    required String tenantId,
    required String feature,
  }) {
    return '$feature:$userId:$tenantId:';
  }
}
