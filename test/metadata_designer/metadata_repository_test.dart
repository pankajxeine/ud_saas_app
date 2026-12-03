import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_sass_app/core/api/rest_api.dart';
import 'package:ud_sass_app/core/config/app_logger.dart';
import 'package:ud_sass_app/core/config/local_storage.dart';
import 'package:ud_sass_app/metadata_designer/repository/metadata_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'returns API envelope failures instead of an empty successful list',
    () async {
      AppLogger.configure(isProduction: false);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      SharedPreferencesStrategy().setPreferencesInstance(preferences);
      AppLocalStorage().setStorage(StorageType.sharedPreferences);

      final repository = LocalMetadataRepository(
        baseUrl: 'https://api.example.test',
        restApi: RestApi(
          baseUrl: 'https://api.example.test',
          dio: Dio()
            ..httpClientAdapter = _ResponseAdapter(
              '{"status":false,"message":"Metadata service unavailable"}',
            ),
        ),
      );

      final response = await repository.fetchAllMetadata();

      expect(response.status, isFalse);
      expect(response.body, isNull);
      expect(response.message, 'Metadata service unavailable');
    },
  );
}

class _ResponseAdapter implements HttpClientAdapter {
  _ResponseAdapter(this.body);

  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
