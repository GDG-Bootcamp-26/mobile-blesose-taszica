import '../models/class_entry.dart';

/// Contract for storing timetable classes.
abstract class ClassRepository {
  Future<List<ClassEntry>> fetchAll();

  /// Creates a class and returns it with its new id.
  Future<ClassEntry> add({
    required String subject,
    required int weekday,
    required int startMinute,
    required int endMinute,
    String room = '',
  });

  Future<void> delete(int id);
}
