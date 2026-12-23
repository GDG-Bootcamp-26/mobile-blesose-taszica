import 'dart:async';
import 'package:flutter/material.dart';
import 'app.dart';
import 'core/reminders/reminder_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(ReminderService.instance.init());
  runApp(const TaszicaApp());
}
