import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taszica/data/repositories/local_class_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalClassRepository', () {
    test('add stores a class and assigns an id', () async {
      final repo = LocalClassRepository();
      final entry = await repo.add(
        subject: 'Chemistry',
        weekday: 1,
        startMinute: 9 * 60,
        endMinute: 10 * 60 + 30,
        room: 'Room 204',
      );

      final stored = (await repo.fetchAll()).single;
      expect(entry.id, greaterThan(0));
      expect(stored.subject, 'Chemistry');
      expect(stored.weekday, 1);
      expect(stored.startMinute, 540);
      expect(stored.room, 'Room 204');
    });

    test('delete removes a class', () async {
      final repo = LocalClassRepository();
      final entry = await repo.add(
        subject: 'Math',
        weekday: 2,
        startMinute: 8 * 60,
        endMinute: 9 * 60,
      );

      await repo.delete(entry.id);
      expect(await repo.fetchAll(), isEmpty);
    });

    test('classes are still there after a new repository instance', () async {
      final first = LocalClassRepository();
      await first.add(
        subject: 'Physics',
        weekday: 3,
        startMinute: 11 * 60,
        endMinute: 12 * 60,
      );

      final second = LocalClassRepository();
      final stored = (await second.fetchAll()).single;
      expect(stored.subject, 'Physics');
    });
  });
}
