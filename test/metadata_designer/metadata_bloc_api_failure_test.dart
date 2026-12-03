import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/config/app_logger.dart';
import 'package:ud_sass_app/core/models/api_operation_response.dart';
import 'package:ud_sass_app/metadata_designer/bloc/metadata_bloc.dart';
import 'package:ud_sass_app/metadata_designer/bloc/metadata_event.dart';
import 'package:ud_sass_app/metadata_designer/models/metadata_module.dart';
import 'package:ud_sass_app/metadata_designer/repository/metadata_repository.dart';

void main() {
  setUp(() => AppLogger.configure(isProduction: false));

  test('exposes repository failures in MetadataState', () async {
    final bloc = MetadataBloc(repository: _FailingMetadataRepository());
    addTearDown(bloc.close);

    final failedState = bloc.stream.firstWhere(
      (state) => state.loadError != null,
    );
    bloc.add(const LoadMetadataModules(forceRefresh: true));

    final state = await failedState;
    expect(state.isLoadingModules, isFalse);
    expect(state.loadError, 'Metadata service unavailable');
  });
}

class _FailingMetadataRepository implements MetadataRepository {
  @override
  Future<ApiOperationResponse<List<MetaModule>>> fetchAllMetadata() async =>
      ApiOperationResponse.error('Metadata service unavailable');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
