import 'package:material_ui/material_ui.dart';

enum AppStatusType { active, inactive, draft, pending, archived, published }

class AppStatusBadge extends StatelessWidget {
  final String label;
  final AppStatusType type;

  const AppStatusBadge({
    super.key,
    required this.label,
    this.type = AppStatusType.active,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      AppStatusType.active => Colors.green,
      AppStatusType.inactive => Colors.grey,
      AppStatusType.draft => Colors.orange,
      AppStatusType.pending => Colors.blue,
      AppStatusType.archived => Colors.blueGrey,
      AppStatusType.published => Colors.green,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 9, color: color),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
