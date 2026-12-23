import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/class_entry.dart';
import '../../shared/widgets/field_label.dart';
import '../../shared/widgets/app_input_decoration.dart';

// Values returned when the class form is saved.
class ClassFormResult {
  const ClassFormResult({
    required this.subject,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
    required this.room,
  });

  final String subject;
  final int weekday;
  final int startMinute;
  final int endMinute;
  final String room;
}

// Add one class to the weekly timetable.
class AddClassPage extends StatefulWidget {
  const AddClassPage({super.key});

  @override
  State<AddClassPage> createState() => _AddClassPageState();
}

class _AddClassPageState extends State<AddClassPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();
  int _weekday = 1;
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 30);
  String? _timeError;

  @override
  void dispose() {
    _subjectController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
      _timeError = null;
    });
  }

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  void _save() {
    final subjectOk = _formKey.currentState?.validate() ?? false;
    if (_minutes(_end) <= _minutes(_start)) {
      setState(() => _timeError = 'The end time must be after the start time.');
    }
    if (!subjectOk || _timeError != null) return;

    Navigator.of(context).pop(
      ClassFormResult(
        subject: _subjectController.text.trim(),
        weekday: _weekday,
        startMinute: _minutes(_start),
        endMinute: _minutes(_end),
        room: _roomController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Class')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Subject'),
                TextFormField(
                  controller: _subjectController,
                  textCapitalization: TextCapitalization.words,
                  decoration: appInputDecoration(cs, hint: 'e.g. Chemistry'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Please enter a subject.'
                      : null,
                ),
                const SizedBox(height: 20),
                const FieldLabel('Day'),
                DropdownButtonFormField<int>(
                  initialValue: _weekday,
                  decoration: appInputDecoration(cs, hint: 'Choose a day'),
                  items: [
                    for (var i = 0; i < weekdayNames.length; i++)
                      DropdownMenuItem(
                        value: i + 1,
                        child: Text(weekdayNames[i]),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _weekday = value);
                  },
                ),
                const SizedBox(height: 20),
                const FieldLabel('Time'),
                Row(
                  children: [
                    Expanded(
                      child: _TimeField(
                        label: 'Start',
                        value: formatClock(_minutes(_start)),
                        onTap: () => _pickTime(start: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimeField(
                        label: 'End',
                        value: formatClock(_minutes(_end)),
                        onTap: () => _pickTime(start: false),
                      ),
                    ),
                  ],
                ),
                if (_timeError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      _timeError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                const FieldLabel('Room (optional)'),
                TextFormField(
                  controller: _roomController,
                  decoration: appInputDecoration(cs, hint: 'e.g. Room 204'),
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
                    label: const Text('Save class'),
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

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.onSurface.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.schedule,
              size: 18,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                Text(value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
