typedef JsonMap = Map<String, dynamic>;

abstract class EntityApiClient {
  Future<dynamic> request({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    JsonMap? body,
  });
}
