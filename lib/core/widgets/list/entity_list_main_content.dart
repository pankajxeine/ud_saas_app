import 'package:material_ui/material_ui.dart';

class EntityListMainContent extends StatelessWidget {
  const EntityListMainContent({
    super.key,
    required this.content,
    this.toolbar,
    this.pagination,
    this.padding = const EdgeInsets.all(20),
    this.toolbarContentSpacing = 20,
    this.contentPaginationSpacing = 16,
  });

  final Widget content;
  final Widget? toolbar;
  final Widget? pagination;
  final EdgeInsetsGeometry padding;
  final double toolbarContentSpacing;
  final double contentPaginationSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (toolbar != null) ...[
            toolbar!,
            SizedBox(height: toolbarContentSpacing),
          ],
          Expanded(child: content),
          if (pagination != null) ...[
            SizedBox(height: contentPaginationSpacing),
            pagination!,
          ],
        ],
      ),
    );
  }
}
