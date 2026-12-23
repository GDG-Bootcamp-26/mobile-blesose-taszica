import 'package:flutter/material.dart';

enum TaskType { assignment, project, test }
extension TaskTypeInfo on TaskType {
  String get label {
    switch (this) {
      case TaskType.assignment: return 'Assignment';
      case TaskType.project: return 'Project';
      case TaskType.test: return 'Test';
    }
  }

  String get plural {
    switch (this) {
      case TaskType.assignment: return 'Assignments';
      case TaskType.project: return 'Projects';
      case TaskType.test: return 'Tests';
    }
  }

  IconData get icon {
    switch (this) {
      case TaskType.assignment: return Icons.assignment_outlined;
      case TaskType.project: return Icons.folder_outlined;
      case TaskType.test: return Icons.quiz_outlined;
    }
  }
}