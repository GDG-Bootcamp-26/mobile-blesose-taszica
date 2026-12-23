import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taszica/data/models/task_type.dart';
import 'package:taszica/data/repositories/local_task_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalTaskRepository', () {
    test('add assigns increasing ids and stores the task', () async {
      final repo = LocalTaskRepository();
      final a = await repo.add(title: 'Essay', type: TaskType.assignment);
      final b = await repo.add(title: 'Quiz', type: TaskType.test);
      expect(b.id, greaterThan(a.id));
      expect((await repo.fetchAll()).length, 2);
    });

    test('update marks a task as completed', () async {
      final repo = LocalTaskRepository();
      final task = await repo.add(title: 'Essay', type: TaskType.assignment);

      await repo.update(task.copyWith(completed: true));
      final stored = (await repo.fetchAll()).single;
      expect(stored.completed, isTrue);
    });

    test('update changes the title, type and due date', () async {
      final repo = LocalTaskRepository();
      final task = await repo.add(title: 'Essay', type: TaskType.assignment);

      await repo.update(task.copyWith(
        title: 'Final essay',
        type: TaskType.project,
        dueDate: DateTime(2027, 1, 5),
      ));
      final stored = (await repo.fetchAll()).single;
      expect(stored.title, 'Final essay');
      expect(stored.type, TaskType.project);
      expect(stored.dueDate, DateTime(2027, 1, 5));
    });

    test('delete removes a task and restore puts it back with the same id',
        () async {
      final repo = LocalTaskRepository();
      final task = await repo.add(
        title: 'Essay',
        type: TaskType.assignment,
        dueDate: DateTime(2026, 12, 20),
      );

      await repo.delete(task.id);
      expect(await repo.fetchAll(), isEmpty);

      await repo.restore(task);
      final restored = (await repo.fetchAll()).single;
      expect(restored.id, task.id);
      expect(restored.title, 'Essay');
    });

    test('tasks are still there after a new repository instance', () async {
      final first = LocalTaskRepository();
      final task = await first.add(
        title: 'Essay',
        type: TaskType.assignment,
        dueDate: DateTime(2026, 12, 20),
      );
      await first.update(task.copyWith(completed: true));

      final second = LocalTaskRepository();
      final stored = (await second.fetchAll()).single;
      expect(stored.title, 'Essay');
      expect(stored.dueDate, DateTime(2026, 12, 20));
      expect(stored.completed, isTrue);
    });
  });
}
