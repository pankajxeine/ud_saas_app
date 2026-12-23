import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../models/json_file_value.dart';

class ReactiveJsonFileField extends StatefulWidget {
  final String formControlName;
  final String label;
  final String? hint;
  final bool required;

  const ReactiveJsonFileField({
    super.key,
    required this.formControlName,
    this.label = 'Upload JSON',
    this.hint = 'Select a JSON file',
    this.required = false,
  });

  @override
  State<ReactiveJsonFileField> createState() => _ReactiveJsonFileFieldState();
}

class _ReactiveJsonFileFieldState extends State<ReactiveJsonFileField> {
  bool _isPicking = false;

  Future<void> _pickFile(AbstractControl control) async {
    if (_isPicking || control.disabled) return;

    setState(() => _isPicking = true);

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );

      if (!mounted || result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.first;
      final bytes = file.bytes;

      if (bytes == null) {
        throw Exception('Unable to read selected file.');
      }

      final content = utf8.decode(bytes);
      final decoded = jsonDecode(content);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('JSON root must be an object.');
      }

      control.updateValue(
        JsonFileValue(
          name: file.name,
          content: content,
          data: decoded,
          size: file.size,
        ),
      );

      control.removeError('invalidJson');
      control.removeError('fileReadError');
      control.markAsTouched();
    } on FormatException {
      if (!mounted) return;

      control.setErrors({...control.errors, 'invalidJson': true});
      control.markAsTouched();
    } catch (_) {
      if (!mounted) return;

      control.setErrors({...control.errors, 'fileReadError': true});
      control.markAsTouched();
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _removeFile(AbstractControl control) {
    control.reset();
    control.removeError('invalidJson');
    control.removeError('fileReadError');
  }

  @override
  Widget build(BuildContext context) {
    return ReactiveFormConsumer(
      builder: (context, form, child) {
        final control = form.control(widget.formControlName);

        final value = control.value;

        final fileName = value is JsonFileValue ? value.name : null;
        final hasError = control.hasErrors && control.touched;

        String? errorMessage;

        if (hasError) {
          if (control.errors.containsKey('invalidJson')) {
            errorMessage = 'Invalid JSON file. Expected a JSON object.';
          } else if (control.errors.containsKey('fileReadError')) {
            errorMessage = 'Unable to read the selected file.';
          } else {
            errorMessage = 'Please select a valid JSON file.';
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),

            OutlinedButton.icon(
              onPressed: control.disabled || _isPicking
                  ? null
                  : () => _pickFile(control),
              icon: _isPicking
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(
                _isPicking
                    ? 'Reading file...'
                    : fileName ?? widget.hint ?? 'Choose file',
              ),
            ),

            if (fileName != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(fileName, overflow: TextOverflow.ellipsis),
                  ),
                  IconButton(
                    tooltip: 'Remove file',
                    onPressed: control.disabled
                        ? null
                        : () => _removeFile(control),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ],

            if (errorMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                errorMessage,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
