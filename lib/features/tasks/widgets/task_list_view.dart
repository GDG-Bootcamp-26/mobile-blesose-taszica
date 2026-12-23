import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task.dart';
import '../../../shared/widgets/app_input_decoration.dart';
import '../../../shared/widgets/empty_state.dart';
import 'task_tile.dart';

enum TaskFilter { all, pending, completed }

// Search box, filter chips and the list of tasks.
class TaskListView extends StatefulWidget {
  const TaskListView({
    super.key,
    required this.tasks,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Task> tasks;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onEdit;
  final ValueChanged<Task> onDelete;

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  final TextEditingController _searchController = TextEditingController();
  TaskFilter _filter = TaskFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Task> get _visibleTasks {
    final query = _searchController.text.trim().toLowerCase();
    return widget.tasks.where((task) {
      final matchesQuery =
          query.isEmpty || task.title.toLowerCase().contains(query);
      final matchesFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !task.completed,
        TaskFilter.completed => task.completed,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (widget.tasks.isEmpty) {
      return EmptyState(
        icon: Icons.event_note_outlined,
        title: widget.emptyTitle,
        message: widget.emptyMessage,
      );
    }

    final visible = _visibleTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: appInputDecoration(
            cs,
            hint: 'Search tasks',
            prefix: const Icon(Icons.search, size: 20),
            suffix: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in TaskFilter.values)
              FilterChip(
                label: Text(switch (filter) {
                  TaskFilter.all => 'All',
                  TaskFilter.pending => 'Pending',
                  TaskFilter.completed => 'Completed',
                }),
                selected: _filter == filter,
                showCheckmark: false,
                selectedColor: AppColors.coral.withValues(alpha: 0.15),
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            title: 'No tasks found',
            message: 'No tasks match your search.',
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visible.length,
            itemBuilder: (context, index) {
              final task = visible[index];
              return Dismissible(
                key: ValueKey('task-${task.id}'),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => widget.onDelete(task),
                background: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                child: TaskTile(
                  task: task,
                  onToggle: () => widget.onToggle(task),
                  onEdit: () => widget.onEdit(task),
                  onDelete: () => widget.onDelete(task),
                ),
              );
            },
          ),
      ],
    );
  }
}
