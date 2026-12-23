import 'dart:convert';
import 'package:material_ui/material_ui.dart';

class AdminRecordForm extends StatefulWidget {
  const AdminRecordForm({
    super.key,
    this.initial = const {},
    required this.onSave,
  });
  final Map<String, dynamic> initial;
  final ValueChanged<Map<String, dynamic>> onSave;
  @override
  State<AdminRecordForm> createState() => _AdminRecordFormState();
}

class _AdminRecordFormState extends State<AdminRecordForm> {
  late final c = TextEditingController(
    text: const JsonEncoder.withIndent('  ').convert(widget.initial),
  );
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('IAM record JSON'),
    content: SizedBox(
      width: 560,
      child: TextField(
        controller: c,
        minLines: 12,
        maxLines: 24,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          helperText: 'Use fields accepted by your Auth Service API.',
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          try {
            final v = jsonDecode(c.text);
            if (v is! Map<String, dynamic>)
              throw const FormatException('Expected JSON object');
            widget.onSave(v);
            Navigator.pop(context);
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('$e')));
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
