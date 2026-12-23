import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/task.dart';
import '../../data/models/task_type.dart';
import 'widgets/task_list_view.dart';

// One screen for a single task type, for example all projects.
class TypeTasksPage extends StatelessWidget {
  const TypeTasksPage({
    super.key,
    required this.type,
    required this.tasks,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskType type;
  final List<Task> tasks;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onEdit;
  final ValueChanged<Task> onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typed = tasks.where((task) => task.type == type).toList();
    final pending = typed.where((task) => !task.completed).length;
    final name = type.plural.toLowerCase();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(type.icon, color: AppColors.coral, size: 22),
              const SizedBox(width: 8),
              Text(
                type.plural,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            typed.isEmpty
                ? 'No $name yet.'
                : '$pending pending of ${typed.length} '
                    '${typed.length == 1 ? name.substring(0, name.length - 1) : name}.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.6),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          TaskListView(
            tasks: typed,
            emptyTitle: 'No $name yet',
            emptyMessage: 'Tap Add Task to add your first one.',
            onToggle: onToggle,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ],
      ),
    );
  }
}
