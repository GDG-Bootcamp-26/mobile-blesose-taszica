import 'package:flutter/material.dart';
import '../../core/reminders/reminder_service.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/class_entry.dart';
import '../../data/models/task.dart';
import '../../data/models/task_type.dart';
import '../../data/repositories/local_class_repository.dart';
import '../../data/repositories/local_task_repository.dart';
import '../../shared/widgets/app_header.dart';
import '../home/home_page.dart';
import '../tasks/add_task_page.dart';
import '../tasks/type_tasks_page.dart';
import '../timetable/add_class_page.dart';
import '../timetable/timetable_page.dart';

// Holds the task and timetable data and the bottom tabs.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final LocalTaskRepository _taskRepository = LocalTaskRepository();
  final LocalClassRepository _classRepository = LocalClassRepository();
  final List<Task> _tasks = [];
  final List<ClassEntry> _classes = [];
  int _index = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await _taskRepository.fetchAll();
    final classes = await _classRepository.fetchAll();
    if (!mounted) return;
    setState(() {
      _tasks
        ..clear()
        ..addAll(tasks);
      _classes
        ..clear()
        ..addAll(classes);
      _sortClasses();
      _loading = false;
    });
  }

  void _sortClasses() {
    _classes.sort((a, b) {
      final byDay = a.weekday.compareTo(b.weekday);
      return byDay != 0 ? byDay : a.startMinute.compareTo(b.startMinute);
    });
  }

  Future<void> _openTaskForm({Task? existing}) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute(builder: (_) => AddTaskPage(existing: existing)),
    );
    if (result == null) return;

    if (existing == null) {
      final task = await _taskRepository.add(
        title: result.title,
        type: result.type,
        dueDate: result.dueDate,
      );
      if (!mounted) return;
      setState(() => _tasks.add(task));
      await ReminderService.instance.schedule(task);
      _showMessage('Task added.');
      return;
    }

    final updated = existing.copyWith(
      title: result.title,
      type: result.type,
      dueDate: result.dueDate,
    );
    await _taskRepository.update(updated);
    if (!mounted) return;
    setState(() {
      final index = _tasks.indexWhere((task) => task.id == existing.id);
      if (index != -1) _tasks[index] = updated;
    });
    await ReminderService.instance.schedule(updated);
    _showMessage('Task updated.');
  }

  Future<void> _editTask(Task task) => _openTaskForm(existing: task);

  Future<void> _toggleTask(Task task) async {
    final updated = task.copyWith(completed: !task.completed);
    await _taskRepository.update(updated);
    if (!mounted) return;
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) _tasks[index] = updated;
    });
    await ReminderService.instance.schedule(updated);
  }

  Future<void> _deleteTask(Task task) async {
    await _taskRepository.delete(task.id);
    await ReminderService.instance.cancel(task.id);
    if (!mounted) return;
    setState(() => _tasks.removeWhere((t) => t.id == task.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Task deleted.'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _restoreTask(task),
          ),
        ),
      );
  }

  Future<void> _restoreTask(Task task) async {
    await _taskRepository.restore(task);
    if (!mounted) return;
    setState(() {
      _tasks.add(task);
      _tasks.sort((a, b) => a.id.compareTo(b.id));
    });
    await ReminderService.instance.schedule(task);
    if (mounted) _showMessage('Task restored.');
  }

  Future<void> _openClassForm() async {
    final result = await Navigator.of(context).push<ClassFormResult>(
      MaterialPageRoute(builder: (_) => const AddClassPage()),
    );
    if (result == null) return;

    final entry = await _classRepository.add(
      subject: result.subject,
      weekday: result.weekday,
      startMinute: result.startMinute,
      endMinute: result.endMinute,
      room: result.room,
    );
    if (!mounted) return;
    setState(() {
      _classes.add(entry);
      _sortClasses();
    });
    _showMessage('Class added.');
  }

  Future<void> _deleteClass(ClassEntry entry) async {
    await _classRepository.delete(entry.id);
    if (!mounted) return;
    setState(() => _classes.removeWhere((item) => item.id == entry.id));
    _showMessage('Class deleted.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onTimetable = _index == 4;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: AppHeader(
                isDark: widget.isDark,
                onToggleTheme: widget.onToggleTheme,
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : IndexedStack(
                      index: _index,
                      children: [
                        HomePage(
                          tasks: _tasks,
                          onAdd: _openTaskForm,
                          onToggle: _toggleTask,
                          onEdit: _editTask,
                          onDelete: _deleteTask,
                        ),
                        for (final type in TaskType.values)
                          TypeTasksPage(
                            type: type,
                            tasks: _tasks,
                            onToggle: _toggleTask,
                            onEdit: _editTask,
                            onDelete: _deleteTask,
                          ),
                        TimetablePage(
                          classes: _classes,
                          onAdd: _openClassForm,
                          onDelete: _deleteClass,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onTimetable ? _openClassForm : _openTaskForm,
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
        icon: Icon(onTimetable ? Icons.add : Icons.add_task),
        label: Text(onTimetable ? 'Add Class' : 'Add Task'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Work',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: 'Tests',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_view_week_outlined),
            selectedIcon: Icon(Icons.calendar_view_week),
            label: 'Timetable',
          ),
        ],
      ),
    );
  }
}
