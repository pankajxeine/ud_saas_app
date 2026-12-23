import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trina_grid/trina_grid.dart';

import '../core/forms/forms.dart';
import '../core/forms/helper/entity_meta_helper.dart';
import '../core/forms/models/entity_meta.dart';
import '../core/widgets/data_table/data_table.dart';
import '../core/widgets/components/loading.dart';
import 'bloc/module_crud_bloc.dart';
import 'bloc/module_crud_event.dart';
import 'bloc/module_crud_state.dart';
import 'bloc/module_metadata_bloc.dart';
import 'repository/module_metadata_repository.dart';
import 'repository/module_record_repository.dart';

class ModuleCrudPage extends StatelessWidget {
  const ModuleCrudPage({
    super.key,
    required this.moduleId,
    required this.metadataRepository,
    required this.recordRepository,
    this.recordId,
  });

  final String moduleId;
  final String? recordId;
  final ModuleMetadataRepository metadataRepository;
  final ModuleRecordRepository recordRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ModuleMetadataBloc(
        moduleId: moduleId,
        repository: metadataRepository,
      )..load(),
      child: _MetadataGate(recordRepository: recordRepository, recordId: recordId),
    );
  }
}

class _MetadataGate extends StatelessWidget {
  const _MetadataGate({required this.recordRepository, this.recordId});
  final ModuleRecordRepository recordRepository;
  final String? recordId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ModuleMetadataBloc, ModuleMetadataState>(
      builder: (context, state) {
        if (state.status == ModuleMetadataStatus.initial ||
            state.status == ModuleMetadataStatus.loading) {
          return const Loading(title: 'Loading module');
        }
        if (state.metadata == null) {
          return _MessageState(
            message: state.error ?? 'Unable to load module metadata.',
            action: () => context.read<ModuleMetadataBloc>().retry(),
          );
        }
        return BlocProvider(
          create: (_) => ModuleCrudBloc(
            metadata: state.metadata!,
            recordRepository: recordRepository,
          )..add(ModuleStarted(recordId: recordId)),
          child: const ModuleCrudContent(),
        );
      },
    );
  }
}

/// Renders the current CRUD state using the BLoC supplied by the caller.
class ModuleCrudContent extends StatelessWidget {
  const ModuleCrudContent({super.key});

  @override
  Widget build(BuildContext context) => const _CrudBody();
}

class _CrudBody extends StatelessWidget {
  const _CrudBody();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ModuleCrudBloc, ModuleCrudState>(
      builder: (context, state) => switch (state.view) {
        ModuleCrudView.list => const _ListView(),
        ModuleCrudView.detail => const _DetailView(),
        ModuleCrudView.create => const _FormView(create: true),
        ModuleCrudView.edit => const _FormView(create: false),
      },
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView();
  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ModuleCrudBloc>();
    return BlocBuilder<ModuleCrudBloc, ModuleCrudState>(
      builder: (context, state) {
        if (state.recordsStatus == ModuleLoadStatus.loading && state.records.isEmpty) {
          return const Loading();
        }
        if (state.recordsStatus == ModuleLoadStatus.failure && state.records.isEmpty) {
          return _MessageState(
            message: state.operationError ?? 'Unable to load records.',
            action: () => bloc.add(const ModuleRefreshRequested()),
          );
        }
        final fields = bloc.metadata.schema.fields
            .where((field) => field.showInTable && !field.writeOnly)
            .toList();
        final canCreate = bloc.metadata.schema.api?.isEnabled('create') ?? false;
        final canDetail = bloc.metadata.schema.api?.isEnabled('detail') ?? false;
        final canUpdate = bloc.metadata.schema.api?.isEnabled('update') ?? false;
        final columns = fields.map((field) => TrinaColumn(
          title: field.label.isEmpty ? field.name : field.label,
          field: field.name,
          type: const {'integer', 'number', 'decimal'}.contains(field.type)
              ? TrinaColumnType.number()
              : TrinaColumnType.text(),
        )).toList();
        final rows = state.records.map((record) => TrinaRow(cells: {
          for (final field in fields) field.name: TrinaCell(value: record[field.name]),
        })).toList();
        return AppDataTable(
          title: bloc.metadata.title,
          subtitle: '${state.total} records',
          columns: columns,
          rows: rows,
          pageSize: state.pageSize,
          mobilePageSize: state.pageSize,
          headerActionsBuilder: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () => bloc.add(const ModuleRefreshRequested()),
                icon: const Icon(Icons.refresh), label: const Text('Refresh'),
              ),
              const SizedBox(width: 8),
              if (canCreate) FilledButton.icon(
                onPressed: () => bloc.add(const ModuleCreateRequested()),
                icon: const Icon(Icons.add), label: const Text('New'),
              ),
            ],
          ),
          onRowTap: (index) {
            if (!canDetail) return;
            final id = bloc.metadata.idForRecord(state.records[index]);
            if (id != null) bloc.add(ModuleDetailRequested(id));
          },
          onRowEdit: (index) {
            if (!canUpdate) return;
            final id = bloc.metadata.idForRecord(state.records[index]);
            if (id != null) bloc.add(ModuleEditRequested(id));
          },
        );
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();
  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ModuleCrudBloc>();
    return BlocBuilder<ModuleCrudBloc, ModuleCrudState>(
      builder: (context, state) {
        final record = state.selected;
        if (record == null) return const Loading();
        final fields = bloc.metadata.schema.fields.where((f) => f.showInDetail && !f.writeOnly);
        final canUpdate = bloc.metadata.schema.api?.isEnabled('update') ?? false;
        final canDelete = bloc.metadata.schema.api?.isEnabled('delete') ?? false;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              IconButton(onPressed: () => bloc.add(const ModuleBackRequested()), icon: const Icon(Icons.arrow_back)),
              Expanded(child: Text(bloc.metadata.title, style: Theme.of(context).textTheme.headlineSmall)),
              if (canUpdate) FilledButton.icon(onPressed: () {
                final id = bloc.metadata.idForRecord(record);
                if (id != null) bloc.add(ModuleEditRequested(id));
              }, icon: const Icon(Icons.edit), label: const Text('Edit')),
              const SizedBox(width: 8),
              if (canDelete) IconButton(onPressed: () => _delete(context, bloc, record), icon: const Icon(Icons.delete_outline)),
            ]),
            const SizedBox(height: 12),
            Expanded(child: ListView(children: [for (final field in fields) ListTile(
              title: Text(field.label.isEmpty ? field.name : field.label),
              subtitle: Text('${record[field.name] ?? ''}'),
            )])),
          ]),
        );
      },
    );
  }

  void _delete(BuildContext context, ModuleCrudBloc bloc, Map<String, dynamic> record) {
    final id = bloc.metadata.idForRecord(record);
    if (id == null) return;
    showDialog<void>(context: context, builder: (dialog) => AlertDialog(
      title: const Text('Delete record?'),
      content: const Text('This action cannot be undone.'),
      actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
        FilledButton(onPressed: () { Navigator.pop(dialog); bloc.add(ModuleDeleteRequested(id)); }, child: const Text('Delete'))],
    ));
  }
}

class _FormView extends StatelessWidget {
  const _FormView({required this.create});
  final bool create;
  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ModuleCrudBloc>();
    final schema = bloc.metadata.schema.toJson();
    final meta = entityMetaFromJson({
      'entityName': bloc.metadata.title,
      'sections': schema['sections'] ?? const [],
      'fields': (schema['fields'] as List? ?? const []).where((field) {
        if (field is! Map) return false;
        final show = (field['visibility'] as Map?)?['show'];
        return show is List && show.map((x) => x.toString()).contains(create ? 'create' : 'edit');
      }).toList(),
    });
    return Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [IconButton(onPressed: () => bloc.add(const ModuleBackRequested()), icon: const Icon(Icons.arrow_back)), Text('${create ? 'New' : 'Edit'} ${bloc.metadata.title}', style: Theme.of(context).textTheme.headlineSmall)]),
      const SizedBox(height: 12),
      Expanded(child: SingleChildScrollView(child: AppReactiveForm(meta: meta, mode: create ? EntityMode.create : EntityMode.edit, initialData: context.select((ModuleCrudBloc b) => b.state.formData), onSubmit: (data) async => bloc.add(ModuleFormSubmitted(data))))),
    ]));
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, required this.action});
  final String message;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(message, textAlign: TextAlign.center), const SizedBox(height: 12), OutlinedButton(onPressed: action, child: const Text('Retry'))]));
}
