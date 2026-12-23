import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
// import 'package:trina_grid/trina_grid.dart';

import '../core/widgets/components/loading.dart';
import '../core/widgets/components/page_state_view.dart';
import '../core/widgets/data_table/data_table.dart';
import '../core/widgets/list/entity_list_page.dart';
import '../core/forms/helper/entity_meta_helper.dart';
import '../core/forms/models/entity_meta.dart';
import '../di/injection.dart';
import 'bloc/module_crud_bloc.dart';
import 'bloc/module_crud_event.dart';
import 'bloc/module_crud_state.dart';
import 'bloc/module_metadata_bloc.dart';
import 'models/module_metadata.dart';
import 'module_crud_page.dart';
import 'repository/module_crud_store.dart';
import 'repository/module_metadata_repository.dart';
import 'repository/module_record_repository.dart';
import 'utils/metadata_presentation_resolver.dart';

/// Entry point for `/entity/:module_meta_id`.
/// Metadata is cached by the repository and the CRUD session is cached by the
/// application-scoped [ModuleCrudStore].
class DynamicModulesPage extends StatelessWidget {
  const DynamicModulesPage({
    super.key,
    required this.moduleMetaId,
    this.recordId,
  });

  final String moduleMetaId;
  final String? recordId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ModuleMetadataBloc(
        moduleId: moduleMetaId,
        repository: sl<ModuleMetadataRepository>(),
      )..load(),
      child: _MetadataGate(moduleMetaId: moduleMetaId, recordId: recordId),
    );
  }
}

class _MetadataGate extends StatelessWidget {
  const _MetadataGate({required this.moduleMetaId, this.recordId});
  final String moduleMetaId;
  final String? recordId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ModuleMetadataBloc, ModuleMetadataState>(
      builder: (context, state) {
        if (state.status == ModuleMetadataStatus.initial ||
            state.status == ModuleMetadataStatus.loading) {
          return const Loading(title: 'Loading module');
        }
        final metadata = state.metadata;
        if (metadata == null) {
          return PageStateView(
            type: PageStateType.error,
            message: state.error ?? 'Unable to load module metadata.',
            action: FilledButton.icon(
              onPressed: () => context.read<ModuleMetadataBloc>().retry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          );
        }

        final store = sl<ModuleCrudStore>();
        final bloc = store.getOrCreate(
          moduleKey: moduleMetaId,
          recordId: recordId,
          metadata: metadata,
          recordRepository: sl<ModuleRecordRepository>(),
        );
        return BlocProvider.value(
          value: bloc,
          child: _DynamicModuleSurface(
            moduleId: moduleMetaId,
            metadata: metadata,
            store: store,
          ),
        );
      },
    );
  }
}

class _DynamicModuleSurface extends StatefulWidget {
  const _DynamicModuleSurface({
    required this.moduleId,
    required this.metadata,
    required this.store,
  });

  final String moduleId;
  final ModuleMetadata metadata;
  final ModuleCrudStore store;

  @override
  State<_DynamicModuleSurface> createState() => _DynamicModuleSurfaceState();
}

class _DynamicModuleSurfaceState extends State<_DynamicModuleSurface> {
  late ModuleViewMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.store.viewMode(widget.moduleId);
  }

  void _setMode(ModuleViewMode mode) {
    widget.store.setViewMode(widget.moduleId, mode);
    setState(() => _mode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ModuleCrudBloc, ModuleCrudState>(
      builder: (context, state) {
        if (state.view != ModuleCrudView.list) {
          return const ModuleCrudContent();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ViewModeToolbar(
              mode: _mode,
              onChanged: _setMode,
              title: widget.metadata.title,
            ),
            Expanded(child: _buildRecords(context, state)),
          ],
        );
      },
    );
  }

  Widget _buildRecords(BuildContext context, ModuleCrudState state) {
    if (state.recordsStatus == ModuleLoadStatus.loading &&
        state.records.isEmpty) {
      return const Loading();
    }
    if (state.recordsStatus == ModuleLoadStatus.failure &&
        state.records.isEmpty) {
      return PageStateView(
        type: PageStateType.error,
        message: state.operationError ?? 'Unable to load records.',
        action: FilledButton.icon(
          onPressed: () => context.read<ModuleCrudBloc>().add(
            const ModuleRefreshRequested(),
          ),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      );
    }

    return switch (_mode) {
      ModuleViewMode.cards => _EntityList(
        metadata: widget.metadata,
        records: state.records,
        total: state.total,
        grid: true,
        onOpen: _openDetail,
        onFullPage: _openFullPage,
        onEdit: _openEdit,
        onCreate: _create,
        onCreateSubmit: _createInSheet,
        onEditSubmit: _editInSheet,
      ),
      ModuleViewMode.list => _EntityList(
        metadata: widget.metadata,
        records: state.records,
        total: state.total,
        grid: false,
        onOpen: _openDetail,
        onFullPage: _openFullPage,
        onEdit: _openEdit,
        onCreate: _create,
        onCreateSubmit: _createInSheet,
        onEditSubmit: _editInSheet,
      ),
      ModuleViewMode.datatable => _EntityDataTable(
        metadata: widget.metadata,
        records: state.records,
        pageSize: state.pageSize,
        onOpen: _openFullPage,
        onEdit: _openEdit,
        onCreate: _create,
      ),
    };
  }

  void _create() =>
      context.read<ModuleCrudBloc>().add(const ModuleCreateRequested());

  void _openDetail(Map<String, dynamic> record) {
    final id = widget.metadata.idForRecord(record);
    if (id != null)
      context.read<ModuleCrudBloc>().add(ModuleDetailRequested(id));
  }

  void _openFullPage(Map<String, dynamic> record) {
    final id = widget.metadata.idForRecord(record);
    if (id == null) return;
    context.go('/entity/${widget.moduleId}/record/${Uri.encodeComponent(id)}');
  }

  void _openEdit(Map<String, dynamic> record) {
    final id = widget.metadata.idForRecord(record);
    if (id != null) context.read<ModuleCrudBloc>().add(ModuleEditRequested(id));
  }

  Future<void> _createInSheet(Map<String, dynamic> data) async {
    await sl<ModuleRecordRepository>().create(
      metadata: widget.metadata,
      data: data,
    );
    if (mounted) {
      context.read<ModuleCrudBloc>().add(const ModuleRefreshRequested());
    }
  }

  Future<void> _editInSheet(
    Map<String, dynamic> record,
    Map<String, dynamic> data,
  ) async {
    final id = widget.metadata.idForRecord(record);
    if (id == null) return;
    await sl<ModuleRecordRepository>().update(
      metadata: widget.metadata,
      id: id,
      data: data,
    );
    if (mounted) {
      context.read<ModuleCrudBloc>().add(const ModuleRefreshRequested());
    }
  }
}

class _ViewModeToolbar extends StatelessWidget {
  const _ViewModeToolbar({
    required this.mode,
    required this.onChanged,
    required this.title,
  });
  final ModuleViewMode mode;
  final ValueChanged<ModuleViewMode> onChanged;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        SegmentedButton<ModuleViewMode>(
          segments: const [
            ButtonSegment(
              value: ModuleViewMode.cards,
              icon: Icon(Icons.grid_view),
              label: Text('Cards'),
            ),
            ButtonSegment(
              value: ModuleViewMode.list,
              icon: Icon(Icons.view_list),
              label: Text('List'),
            ),
            ButtonSegment(
              value: ModuleViewMode.datatable,
              icon: Icon(Icons.table_rows),
              label: Text('Table'),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (value) => onChanged(value.first),
        ),
      ],
    ),
  );
}

class _EntityList extends StatelessWidget {
  const _EntityList({
    required this.metadata,
    required this.records,
    required this.total,
    required this.grid,
    required this.onOpen,
    required this.onFullPage,
    required this.onEdit,
    required this.onCreate,
    required this.onCreateSubmit,
    required this.onEditSubmit,
  });
  final ModuleMetadata metadata;
  final List<Map<String, dynamic>> records;
  final int total;
  final bool grid;
  final void Function(Map<String, dynamic>) onOpen;
  final void Function(Map<String, dynamic>) onFullPage;
  final void Function(Map<String, dynamic>) onEdit;
  final VoidCallback onCreate;
  final Future<void> Function(Map<String, dynamic>) onCreateSubmit;
  final Future<void> Function(Map<String, dynamic>, Map<String, dynamic>)
  onEditSubmit;

  @override
  Widget build(BuildContext context) {
    final presentation = MetadataPresentationResolver(metadata);
    return EntityListPage<Map<String, dynamic>>(
    key: ValueKey(grid),
    title: metadata.title,
    items: records,
    titleBuilder: presentation.title,
    subtitleBuilder: presentation.subtitle,
    descriptionBuilder: presentation.description,
    iconBuilder: (_) => presentation.icon(),
    statusBuilder: presentation.status,
    metadataBuilder: presentation.cardMetadata,
    stats: presentation.statistics(total: total, records: records),
    onCreate: metadata.schema.api?.isEnabled('create') == true
        ? onCreate
        : null,
    formMeta: _formMeta(metadata),
    formDataBuilder: (record) => record,
    onCreateSubmit: metadata.schema.api?.isEnabled('create') == true
        ? onCreateSubmit
        : null,
    onEditSubmit: metadata.schema.api?.isEnabled('update') == true
        ? onEditSubmit
        : null,
    onTap: metadata.schema.api?.isEnabled('detail') == true ? onOpen : null,
    quickViewOnTap: true,
    quickViewBuilder: (context, record) =>
        _QuickRecordView(metadata: metadata, record: record),
    onOpenFullPage: metadata.schema.api?.isEnabled('detail') == true
        ? onFullPage
        : null,
    onEdit: metadata.schema.api?.isEnabled('update') == true ? onEdit : null,
    showStatistics: true,
    showStatusFilter: false,
    showPagination: false,
    showGrid: grid,
  );
  }
}

EntityMeta _formMeta(ModuleMetadata metadata) {
  final schema = metadata.schema.toJson();
  final fields = (schema['fields'] as List? ?? const []).whereType<Map>().where(
    (field) {
      final show = (field['visibility'] as Map?)?['show'];
      return show is List && show.isNotEmpty;
    },
  ).toList();
  return entityMetaFromJson({
    'entityName': metadata.title,
    'sections': schema['sections'] ?? const [],
    'fields': fields,
  });
}

class _QuickRecordView extends StatelessWidget {
  const _QuickRecordView({required this.metadata, required this.record});

  final ModuleMetadata metadata;
  final Map<String, dynamic> record;

  @override
  Widget build(BuildContext context) {
    final fields = metadata.schema.fields
        .where((field) => field.showInDetail && !field.writeOnly)
        .toList();
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: fields.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final field = fields[index];
        return ListTile(
          title: Text(field.label.isEmpty ? field.name : field.label),
          subtitle: Text('${record[field.name] ?? ''}'),
          dense: true,
        );
      },
    );
  }
}

class _EntityDataTable extends StatelessWidget {
  const _EntityDataTable({
    required this.metadata,
    required this.records,
    required this.pageSize,
    required this.onOpen,
    required this.onEdit,
    required this.onCreate,
  });
  final ModuleMetadata metadata;
  final List<Map<String, dynamic>> records;
  final int pageSize;
  final void Function(Map<String, dynamic>) onOpen;
  final void Function(Map<String, dynamic>) onEdit;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final fields = metadata.schema.fields
        .where((field) => field.showInTable && !field.writeOnly)
        .toList();
    return AppDataTable(
      title: metadata.title,
      subtitle: '${records.length} records',
      pageSize: pageSize,
      mobilePageSize: pageSize,
      columns: [
        for (final field in fields)
          TrinaColumn(
            title: field.label,
            field: field.name,
            type: TrinaColumnType.text(),
          ),
      ],
      rows: [
        for (final record in records)
          TrinaRow(
            cells: {
              for (final field in fields)
                field.name: TrinaCell(value: record[field.name]),
            },
          ),
      ],
      headerActionsBuilder: metadata.schema.api?.isEnabled('create') == true
          ? FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('New'),
            )
          : null,
      onRowTap: metadata.schema.api?.isEnabled('detail') == true
          ? (index) => onOpen(records[index])
          : null,
      onRowEdit: metadata.schema.api?.isEnabled('update') == true
          ? (index) => onEdit(records[index])
          : null,
    );
  }
}

/* String _recordTitle(ModuleMetadata metadata, Map<String, dynamic> record) {
  final fields = metadata.schema.fields.where((field) => field.showInTable);
  if (fields.isEmpty && metadata.schema.fields.isEmpty) return metadata.title;
  final field = fields.isNotEmpty ? fields.first : metadata.schema.fields.first;
  return '${record[field.name] ?? metadata.title}';
}

String _recordSubtitle(ModuleMetadata metadata, Map<String, dynamic> record) =>
    metadata.schema.fields
        .where((field) => field.showInTable)
        .take(3)
        .map((field) => '${field.label}: ${record[field.name] ?? ''}')
        .join('  •  ');

*/

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}
