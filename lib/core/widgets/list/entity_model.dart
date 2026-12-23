import 'package:material_ui/material_ui.dart';

enum EntityStatus { active, inactive, draft, pending, archived }

enum EntityStatusFilter { all, active, inactive }

class EntityMetadata {
  final String label;
  final IconData? icon;
  final Color? color;

  const EntityMetadata({required this.label, this.icon, this.color});
}

class EntityStat {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const EntityStat({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });
}
