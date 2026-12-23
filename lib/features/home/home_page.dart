import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/task.dart';
import '../tasks/widgets/task_list_view.dart';
import 'widget/summary_card.dart';

// The home screen: counters, the "Due today" strip and all tasks.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.tasks,
    required this.onAdd,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Task> tasks;
  final VoidCallback onAdd;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onEdit;
  final ValueChanged<Task> onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final completed = tasks.where((task) => task.completed).length;
    final pending = tasks.length - completed;
    final now = DateTime.now();
    final dueToday = tasks
        .where((task) =>
            !task.completed &&
            task.dueDate != null &&
            isDueToday(task.dueDate!, now))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            pending == 0
                ? 'You have no pending tasks. Great work.'
                : 'You have $pending task${pending == 1 ? '' : 's'} left to finish.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.6),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          SummaryCard(total: tasks.length, completed: completed),
          if (dueToday.isNotEmpty) ...[
            const SizedBox(height: 14),
            _DueTodayCard(tasks: dueToday),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                'Academic Tasks',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TaskListView(
            tasks: tasks,
            emptyTitle: 'No tasks yet',
            emptyMessage: 'Tap Add Task to log your first deadline.',
            onToggle: onToggle,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ],
      ),
    );
  }
}

class _DueTodayCard extends StatelessWidget {
  const _DueTodayCard({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.coral.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coral.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.alarm, size: 20, color: AppColors.coral),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Due today (${tasks.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(height: 4),
                for (final task in tasks)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      task.title,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
