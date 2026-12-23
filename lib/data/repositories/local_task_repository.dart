import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/task_type.dart';
import 'task_repository.dart';

// Stores tasks on the device with shared_preferences.
class LocalTaskRepository implements TaskRepository {
  static const String storageKey = 'tasks';

  final List<Task> _items = [];
  int _nextId = 1;
  bool _loaded = false;

  Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return;

    final saved = jsonDecode(raw) as List<dynamic>;
    for (final item in saved) {
      final task = Task.fromJson(item as Map<String, dynamic>);
      _items.add(task);
      if (task.id >= _nextId) _nextId = task.id + 1;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(_items.map((task) => task.toJson()).toList()),
    );
  }

  @override
  Future<List<Task>> fetchAll() async {
    await _load();
    return List<Task>.of(_items);
  }

  @override
  Future<Task> add({
    required String title,
    required TaskType type,
    DateTime? dueDate,
  }) async {
    await _load();
    final task = Task(
      id: _nextId++,
      title: title,
      type: type,
      dueDate: dueDate,
    );
    _items.add(task);
    await _save();
    return task;
  }

  @override
  Future<void> update(Task task) async {
    await _load();
    final index = _items.indexWhere((t) => t.id == task.id);
    if (index != -1) _items[index] = task;
    await _save();
  }

  @override
  Future<void> delete(int id) async {
    await _load();
    _items.removeWhere((t) => t.id == id);
    await _save();
  }

  @override
  Future<void> restore(Task task) async {
    await _load();
    if (_items.any((t) => t.id == task.id)) return;
    _items.add(task);
    await _save();
  }
}
