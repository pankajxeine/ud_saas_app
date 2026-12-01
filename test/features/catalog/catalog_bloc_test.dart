import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/features/catalog/bloc/catalog_bloc.dart';
import 'package:ud_sass_app/features/catalog/bloc/catalog_event.dart';
import 'package:ud_sass_app/features/catalog/models/catalog_module.dart';
import 'package:ud_sass_app/features/catalog/repository/catalog_repository.dart';

void main() {
  test('selects a loaded module without fetching module details', () async {
    const module = CatalogModule(
      moduleId: 'module-1',
      applicationId: 'application-1',
      moduleCode: 'MOD1',
      name: 'Module 1',
    );
    final repository = _CatalogRepository([module]);
    final bloc = CatalogBloc(repository);
    addTearDown(bloc.close);

    final modulesLoaded = bloc.stream.firstWhere(
      (state) => state.modules.isNotEmpty,
    );
    bloc.add(LoadModules());
    await modulesLoaded;

    final moduleSelected = bloc.stream.firstWhere(
      (state) => state.selectedModuleId == module.moduleId,
    );
    bloc.add(SelectModule(module.moduleId));
    final state = await moduleSelected;

    expect(state.selectedModule, module);
    expect(repository.modulesCalls, 1);
    expect(repository.moduleByIdCalls, 0);
  });
}

class _CatalogRepository implements CatalogRepository {
  _CatalogRepository(this.moduleRecords);

  final List<CatalogModule> moduleRecords;
  int modulesCalls = 0;
  int moduleByIdCalls = 0;

  @override
  Future<List<CatalogModule>> modules({
    String? applicationId,
    String? categoryId,
  }) async {
    modulesCalls++;
    return moduleRecords;
  }

  @override
  Future<CatalogModule> moduleById(String id) async {
    moduleByIdCalls++;
    throw StateError('Unexpected module detail request');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
