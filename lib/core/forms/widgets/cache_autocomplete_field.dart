import 'package:flutter/material.dart';

class CachedAutocompleteField<T extends Object> extends StatelessWidget {
  const CachedAutocompleteField({
    super.key,
    required this.options,
    required this.displayString,
    required this.onSelected,
    this.initialValue,
    this.label,
    this.hintText,
    this.validator,
    this.enabled = true,
    this.minCharacters = 0,
  });

  final List<T> options;
  final String Function(T item) displayString;
  final ValueChanged<T?> onSelected;
  final T? initialValue;

  final String? label;
  final String? hintText;
  final String? Function(T?)? validator;
  final bool enabled;
  final int minCharacters;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: initialValue,
      validator: validator,
      builder: (field) {
        return Autocomplete<T>(
          initialValue: TextEditingValue(
            text: field.value == null ? '' : displayString(field.value as T),
          ),
          displayStringForOption: displayString,
          optionsBuilder: (textEditingValue) {
            final query = textEditingValue.text.trim().toLowerCase();

            if (query.length < minCharacters) {
              return const Iterable.empty();
            }

            return options.where(
              (item) => displayString(item).toLowerCase().contains(query),
            );
          },
          onSelected: (item) {
            field.didChange(item);
            onSelected(item);
          },
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              onChanged: (_) {
                // Clear the selected model if the user edits its text.
                if (field.value != null) {
                  field.didChange(null);
                  onSelected(null);
                }
              },
              onFieldSubmitted: (_) => onFieldSubmitted(),
              decoration: InputDecoration(
                labelText: label,
                hintText: hintText,
                errorText: field.errorText,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
            );
          },
        );
      },
    );
  }
}
