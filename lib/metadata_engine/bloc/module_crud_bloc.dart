import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/module_metadata.dart';
import '../repository/module_record_repository.dart';
import 'module_crud_event.dart';
import 'module_crud_state.dart';

/// Generic metadata-driven CRUD coordinator.
///
/// This bloc can manage CRUD operations for any module because all API
/// operations, fields, grid configuration and record identification are
/// resolved through [ModuleMetadata] and [ModuleRecordRepository].
///
/// Recommended lifecycle:
/// - ModuleMetadataBloc: global metadata cache.
/// - ModuleCrudBloc: one instance per active dynamic entity page.
///
/// Do not create a separate CRUD implementation for each module.
class ModuleCrudBloc extends Bloc<ModuleCrudEvent, ModuleCrudState> {
  ModuleCrudBloc({required this.metadata, required this.recordRepository})
    : super(ModuleCrudState(pageSize: metadata.schema.grid?.pageSize ?? 20)) {
    on<ModuleStarted>(_onStarted);
    on<ModuleRefreshRequested>(_onRefresh);
    on<ModuleSearchChanged>(_onSearchChanged);
    on<ModuleFiltersChanged>(_onFiltersChanged);
    on<ModulePageChanged>(_onPageChanged);

    on<ModuleCreateRequested>(_onCreate);
    on<ModuleDetailRequested>(_onDetail);
    on<ModuleEditRequested>(_onEdit);
    on<ModuleFormSubmitted>(_onSubmit);
    on<ModuleDeleteRequested>(_onDelete);
    on<ModuleBackRequested>(_onBack);
  }

  final ModuleMetadata metadata;
  final ModuleRecordRepository recordRepository;

  Timer? _searchDebounce;

  // Prevent stale list/detail responses from replacing newer data.
  int _listRequestId = 0;
  int _detailRequestId = 0;

  // Prevent simultaneous create/update/delete operations.
  bool _operationInProgress = false;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  Future<void> _onStarted(
    ModuleStarted event,
    Emitter<ModuleCrudState> emit,
  ) async {
    if (event.recordId != null && event.recordId!.isNotEmpty) {
      add(ModuleDetailRequested(event.recordId!));
      return;
    }

    add(const ModuleRefreshRequested());
  }

  // ---------------------------------------------------------------------------
  // List / Refresh
  // ---------------------------------------------------------------------------

  Future<void> _onRefresh(
    ModuleRefreshRequested event,
    Emitter<ModuleCrudState> emit,
  ) async {
    _searchDebounce?.cancel();

    await _loadRecords(emit);
  }

  Future<void> _loadRecords(Emitter<ModuleCrudState> emit) async {
    final requestId = ++_listRequestId;

    emit(
      state.copyWith(
        recordsStatus: ModuleLoadStatus.loading,
        clearOperationError: true,
      ),
    );

    try {
      final result = await recordRepository.list(
        metadata: metadata,
        page: state.page,
        pageSize: state.pageSize,
        search: state.search,
        filters: state.filters,
      );

      // Ignore an outdated response.
      if (emit.isDone || requestId != _listRequestId) return;

      emit(
        state.copyWith(
          recordsStatus: ModuleLoadStatus.success,
          records: result.items,
          total: result.total,
        ),
      );
    } catch (error) {
      if (emit.isDone || requestId != _listRequestId) return;

      emit(
        state.copyWith(
          recordsStatus: ModuleLoadStatus.failure,
          operationError: error.toString(),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  void _onSearchChanged(
    ModuleSearchChanged event,
    Emitter<ModuleCrudState> emit,
  ) {
    emit(state.copyWith(search: event.query, page: 1));

    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!isClosed) {
        add(const ModuleRefreshRequested());
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Filters
  // ---------------------------------------------------------------------------

  void _onFiltersChanged(
    ModuleFiltersChanged event,
    Emitter<ModuleCrudState> emit,
  ) {
    _searchDebounce?.cancel();

    emit(
      state.copyWith(
        filters: Map<String, dynamic>.unmodifiable(event.filters),
        page: 1,
      ),
    );

    add(const ModuleRefreshRequested());
  }

  // ---------------------------------------------------------------------------
  // Pagination
  // ---------------------------------------------------------------------------

  void _onPageChanged(ModulePageChanged event, Emitter<ModuleCrudState> emit) {
    if (event.page < 1 || event.page == state.page) return;

    _searchDebounce?.cancel();

    emit(state.copyWith(page: event.page));

    add(const ModuleRefreshRequested());
  }

  // ---------------------------------------------------------------------------
  // Create
  // ---------------------------------------------------------------------------

  void _onCreate(ModuleCreateRequested event, Emitter<ModuleCrudState> emit) {
    _detailRequestId++;

    emit(
      state.copyWith(
        view: ModuleCrudView.create,
        formData: const <String, dynamic>{},
        clearSelected: true,
        detailStatus: ModuleLoadStatus.initial,
        operation: ModuleOperation.idle,
        clearOperationError: true,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Detail
  // ---------------------------------------------------------------------------

  Future<void> _onDetail(
    ModuleDetailRequested event,
    Emitter<ModuleCrudState> emit,
  ) async {
    await _loadRecord(id: event.id, view: ModuleCrudView.detail, emit: emit);
  }

  // ---------------------------------------------------------------------------
  // Edit
  // ---------------------------------------------------------------------------

  Future<void> _onEdit(
    ModuleEditRequested event,
    Emitter<ModuleCrudState> emit,
  ) async {
    await _loadRecord(id: event.id, view: ModuleCrudView.edit, emit: emit);
  }

  Future<void> _loadRecord({
    required String id,
    required ModuleCrudView view,
    required Emitter<ModuleCrudState> emit,
  }) async {
    if (id.isEmpty) return;

    final requestId = ++_detailRequestId;

    emit(
      state.copyWith(
        view: view,
        detailStatus: ModuleLoadStatus.loading,
        clearSelected: true,
        clearOperationError: true,
      ),
    );

    try {
      final record = await recordRepository.detail(metadata: metadata, id: id);

      // Ignore an outdated detail response.
      if (emit.isDone || requestId != _detailRequestId) return;

      emit(
        state.copyWith(
          detailStatus: ModuleLoadStatus.success,
          selected: record,
          formData: record,
          view: view,
        ),
      );
    } catch (error) {
      if (emit.isDone || requestId != _detailRequestId) return;

      emit(
        state.copyWith(
          detailStatus: ModuleLoadStatus.failure,
          operationError: error.toString(),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Create / Update Submit
  // ---------------------------------------------------------------------------

  Future<void> _onSubmit(
    ModuleFormSubmitted event,
    Emitter<ModuleCrudState> emit,
  ) async {
    if (_operationInProgress) return;

    _operationInProgress = true;

    emit(
      state.copyWith(
        operation: ModuleOperation.loading,
        formData: Map<String, dynamic>.unmodifiable(event.data),
        clearOperationError: true,
      ),
    );

    try {
      if (state.view == ModuleCrudView.edit) {
        final selected = state.selected;

        if (selected == null) {
          throw StateError(
            'Unable to update the record. No record is selected.',
          );
        }

        final id = metadata.idForRecord(selected);

        if (id == null || id.isEmpty) {
          throw StateError('Unable to identify the record being edited.');
        }

        await recordRepository.update(
          metadata: metadata,
          id: id,
          data: event.data,
        );
      } else if (state.view == ModuleCrudView.create) {
        await recordRepository.create(metadata: metadata, data: event.data);
      } else {
        throw StateError(
          'Form submission is not valid in the current CRUD view.',
        );
      }

      if (emit.isDone) return;

      // Mutation succeeded. Return to list and refresh its data.
      emit(
        state.copyWith(
          operation: ModuleOperation.success,
          view: ModuleCrudView.list,
          clearSelected: true,
          detailStatus: ModuleLoadStatus.initial,
        ),
      );

      await _loadRecords(emit);
    } catch (error) {
      if (emit.isDone) return;

      emit(
        state.copyWith(
          operation: ModuleOperation.failure,
          operationError: error.toString(),
        ),
      );
    } finally {
      _operationInProgress = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Delete
  // ---------------------------------------------------------------------------

  Future<void> _onDelete(
    ModuleDeleteRequested event,
    Emitter<ModuleCrudState> emit,
  ) async {
    if (_operationInProgress) return;

    if (event.id.isEmpty) {
      emit(
        state.copyWith(
          operation: ModuleOperation.failure,
          operationError: 'Unable to identify the record to delete.',
        ),
      );
      return;
    }

    _operationInProgress = true;

    emit(
      state.copyWith(
        operation: ModuleOperation.loading,
        clearOperationError: true,
      ),
    );

    try {
      await recordRepository.delete(metadata: metadata, id: event.id);

      if (emit.isDone) return;

      emit(
        state.copyWith(
          operation: ModuleOperation.success,
          view: ModuleCrudView.list,
          clearSelected: true,
          detailStatus: ModuleLoadStatus.initial,
        ),
      );

      await _loadRecords(emit);
    } catch (error) {
      if (emit.isDone) return;

      emit(
        state.copyWith(
          operation: ModuleOperation.failure,
          operationError: error.toString(),
        ),
      );
    } finally {
      _operationInProgress = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Back to List
  // ---------------------------------------------------------------------------

  void _onBack(ModuleBackRequested event, Emitter<ModuleCrudState> emit) {
    // Invalidate any pending detail request.
    _detailRequestId++;

    emit(
      state.copyWith(
        view: ModuleCrudView.list,
        operation: ModuleOperation.idle,
        detailStatus: ModuleLoadStatus.initial,
        clearSelected: true,
        clearOperationError: true,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  Future<void> close() {
    _searchDebounce?.cancel();

    // Invalidate pending responses.
    _listRequestId++;
    _detailRequestId++;

    return super.close();
  }
}
