import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_admin_bloc.dart';
import '../bloc/auth_admin_event.dart';
import '../bloc/auth_admin_state.dart';
import 'admin_record_form.dart';

class AdminResourcePage extends StatelessWidget {
  const AdminResourcePage({
    super.key,
    required this.resource,
    required this.title,
  });

  final String resource;
  final String title;

  @override
  Widget build(BuildContext context) {
    context.read<AuthAdminBloc>().add(AdminSelectResource(resource));

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthAdminBloc>().add(AdminReload());
            },
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AdminRecordForm(
                  onSave: (payload) {
                    context.read<AuthAdminBloc>().add(
                      AdminCreate(resource, payload),
                    );
                  },
                ),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: BlocBuilder<AuthAdminBloc, AuthAdminState>(
        builder: (context, state) {
          if (state.loading && state.records.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null && state.records.isEmpty) {
            return Center(child: Text(state.error!));
          }

          if (state.records.isEmpty) {
            return const Center(child: Text('No records found.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.records.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final record = state.records[index];

              return ListTile(
                title: Text(record.title),
                subtitle: Text(
                  '${record.id}\n'
                  '${record.data.entries.take(3).map((entry) => '${entry.key}: ${entry.value}').join(' · ')}',
                ),
                isThreeLine: true,
                trailing: Wrap(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AdminRecordForm(
                            initial: record.data,
                            onSave: (payload) {
                              context.read<AuthAdminBloc>().add(
                                AdminUpdate(resource, record.id, payload),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Delete record?'),
                            content: Text(record.title),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext, false);
                                },
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext, true);
                                },
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true && context.mounted) {
                          context.read<AuthAdminBloc>().add(
                            AdminDelete(resource, record.id),
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
