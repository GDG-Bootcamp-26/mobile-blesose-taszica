import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/task_type.dart';
import '../../shared/widgets/app_input_decoration.dart';
import '../../shared/widgets/field_label.dart';
import '../../data/models/task.dart';

// Values returned when the form is saved.
class TaskFormResult {
  const TaskFormResult({
    required this.title,
    required this.type,
    required this.dueDate,
  });

  final String title;
  final TaskType type;
  final DateTime dueDate;
}

/// Add a new academic task, or edit an existing one.
class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key, this.existing});

  final Task? existing;

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late TaskType _type;
  DateTime? _dueDate;
  String? _dateError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _type = widget.existing?.type ?? TaskType.assignment;
    _dueDate = widget.existing?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() {
      _dueDate = picked;
      _dateError = null;
    });
  }

  void _save() {
    final titleOk = _formKey.currentState?.validate() ?? false;
    if (_dueDate == null) {
      setState(() => _dateError = 'Please choose a due date.');
    }
    if (!titleOk || _dueDate == null) return;

    Navigator.of(context).pop(
      TaskFormResult(
        title: _titleController.text.trim(),
        type: _type,
        dueDate: _dueDate!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'Add Task'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Task title'),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: appInputDecoration(
                    cs,
                    hint: 'e.g. Chemistry lab report',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter a task title.'
                      : null,
                ),
                const SizedBox(height: 20),
                const FieldLabel('Task type'),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<TaskType>(
                    segments: [
                      for (final type in TaskType.values)
                        ButtonSegment(
                          value: type,
                          label: Text(type.label),
                          icon: Icon(type.icon, size: 18),
                        ),
                    ],
                    selected: {_type},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        setState(() => _type = selection.first),
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor:
                          AppColors.coral.withValues(alpha: 0.15),
                      selectedForegroundColor: AppColors.coral,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const FieldLabel('Due date'),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickDate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _dateError == null
                            ? cs.onSurface.withValues(alpha: 0.12)
                            : Colors.redAccent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _dueDate == null
                              ? 'Choose a date'
                              : formatDate(_dueDate!),
                          style: TextStyle(
                            fontSize: 14,
                            color: _dueDate == null
                                ? cs.onSurface.withValues(alpha: 0.5)
                                : cs.onSurface,
                          ),
                        ),
                        const Spacer(),
                        if (_dueDate != null)
                          Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: cs.onSurface.withValues(alpha: 0.4),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_dateError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      _dateError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.check, size: 20),
                    label: Text(_isEditing ? 'Save changes' : 'Save task'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
