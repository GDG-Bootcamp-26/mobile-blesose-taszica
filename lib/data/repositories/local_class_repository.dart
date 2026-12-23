import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/class_entry.dart';
import 'class_repository.dart';

// Stores timetable classes on the device with shared_preferences.
class LocalClassRepository implements ClassRepository {
  static const String storageKey = 'classes';

  final List<ClassEntry> _items = [];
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
      final entry = ClassEntry.fromJson(item as Map<String, dynamic>);
      _items.add(entry);
      if (entry.id >= _nextId) _nextId = entry.id + 1;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(_items.map((entry) => entry.toJson()).toList()),
    );
  }

  @override
  Future<List<ClassEntry>> fetchAll() async {
    await _load();
    return List<ClassEntry>.of(_items);
  }

  @override
  Future<ClassEntry> add({
    required String subject,
    required int weekday,
    required int startMinute,
    required int endMinute,
    String room = '',
  }) async {
    await _load();
    final entry = ClassEntry(
      id: _nextId++,
      subject: subject,
      weekday: weekday,
      startMinute: startMinute,
      endMinute: endMinute,
      room: room,
    );
    _items.add(entry);
    await _save();
    return entry;
  }

  @override
  Future<void> delete(int id) async {
    await _load();
    _items.removeWhere((entry) => entry.id == id);
    await _save();
  }
}
