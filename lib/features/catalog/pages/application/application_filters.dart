import 'package:material_ui/material_ui.dart';

class ApplicationFilters extends StatefulWidget {
  final List<String> categories;
  final List<String> modules;

  final String? selectedCategory;
  final String? selectedModule;

  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onModuleChanged;

  const ApplicationFilters({
    super.key,
    required this.categories,
    required this.modules,
    required this.selectedCategory,
    required this.selectedModule,
    required this.onCategoryChanged,
    required this.onModuleChanged,
  });

  @override
  State<ApplicationFilters> createState() => _ApplicationFiltersState();
}

class _ApplicationFiltersState extends State<ApplicationFilters> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          title: 'Category',
          icon: Icons.category_outlined,
        ),

        const SizedBox(height: 12),

        _buildDropdown(
          hint: 'All categories',
          value: widget.selectedCategory,
          items: widget.categories,
          onChanged: widget.onCategoryChanged,
        ),

        const SizedBox(height: 24),

        _buildSectionHeader(
          context,
          title: 'Module',
          icon: Icons.widgets_outlined,
        ),

        const SizedBox(height: 12),

        _buildDropdown(
          hint: 'All modules',
          value: widget.selectedModule,
          items: widget.modules,
          onChanged: widget.onModuleChanged,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      items: [
        DropdownMenuItem<String>(value: null, child: Text(hint)),
        ...items.toSet().map(
          (item) => DropdownMenuItem<String>(
            value: item,
            child: Text(item, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
