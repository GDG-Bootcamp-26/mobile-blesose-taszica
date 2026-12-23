import '../models/task.dart';
import '../models/task_type.dart';

// Contract for storing tasks.
abstract class TaskRepository {
  Future<List<Task>> fetchAll();

// Creates a task and returns it with its new id.
  Future<Task> add({
    required String title,
    required TaskType type,
    DateTime? dueDate,
  });

  Future<void> update(Task task);
  Future<void> delete(int id);
  // Puts back a task that was deleted, with the same id.
  Future<void> restore(Task task);
}
