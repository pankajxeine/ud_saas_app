import '../bloc/module_crud_bloc.dart';
import '../bloc/module_crud_event.dart';
import '../models/module_metadata.dart';
import 'module_record_repository.dart';

enum ModuleViewMode { cards, list, datatable }

/// Application-scoped sessions for dynamic entities.
class ModuleCrudStore {
  final Map<String, ModuleCrudBloc> _sessions = {};
  final Map<String, ModuleViewMode> _viewModes = {};
  final Map<String, String> _recordSelections = {};

  ModuleCrudBloc getOrCreate({
    String? moduleKey,
    String? recordId,
    required ModuleMetadata metadata,
    required ModuleRecordRepository recordRepository,
  }) {
    final key = moduleKey ?? metadata.moduleId;
    final existing = _sessions[key];
    if (existing != null && !existing.isClosed) {
      if (recordId != null &&
          recordId.isNotEmpty &&
          _recordSelections[key] != recordId) {
        _recordSelections[key] = recordId;
        existing.add(ModuleDetailRequested(recordId));
      }
      return existing;
    }

    final bloc = ModuleCrudBloc(
      metadata: metadata,
      recordRepository: recordRepository,
    )..add(ModuleStarted(recordId: recordId));
    _sessions[key] = bloc;
    if (recordId != null && recordId.isNotEmpty) {
      _recordSelections[key] = recordId;
    }
    return bloc;
  }

  ModuleViewMode viewMode(String moduleId) =>
      _viewModes[moduleId] ?? ModuleViewMode.cards;

  void setViewMode(String moduleId, ModuleViewMode mode) {
    _viewModes[moduleId] = mode;
  }

  Future<void> close(String moduleId) async {
    final bloc = _sessions.remove(moduleId);
    _viewModes.remove(moduleId);
    _recordSelections.remove(moduleId);
    await bloc?.close();
  }

  Future<void> clear() async {
    final sessions = _sessions.values.toList();
    _sessions.clear();
    _viewModes.clear();
    _recordSelections.clear();
    for (final session in sessions) {
      await session.close();
    }
  }
}
