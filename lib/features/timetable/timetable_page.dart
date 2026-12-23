import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/class_entry.dart';

// Weekly timetable: Monday to Friday, 08:00 to 20:00.
class TimetablePage extends StatelessWidget {
  const TimetablePage({
    super.key,
    required this.classes,
    required this.onAdd,
    required this.onDelete,
  });

  final List<ClassEntry> classes;
  final VoidCallback onAdd;
  final ValueChanged<ClassEntry> onDelete;

  static const int _firstHour = 8;
  static const int _lastHour = 20;
  static const double _hourHeight = 64;
  static const double _dayWidth = 116;
  static const double _timeWidth = 44;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Weekly Timetable',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            classes.isEmpty
                ? 'Add your classes to plan the week.'
                : 'Monday to Friday, 08:00 to 20:00.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.6),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _timeWidth + _dayWidth * weekdayNames.length,
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: _timeWidth),
                      for (var day = 1; day <= weekdayNames.length; day++)
                        SizedBox(
                          width: _dayWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Center(
                              child: Text(
                                weekdayShortName(day),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(
                    height: (_lastHour - _firstHour) * _hourHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: _timeWidth,
                          child: Column(
                            children: [
                              for (var hour = _firstHour;
                                  hour < _lastHour;
                                  hour++)
                                SizedBox(
                                  height: _hourHeight,
                                  child: Align(
                                    alignment: Alignment.topRight,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 2,
                                        right: 6,
                                      ),
                                      child: Text(
                                        '${hour.toString().padLeft(2, '0')}:00',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: cs.onSurface
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        for (var day = 1; day <= weekdayNames.length; day++)
                          SizedBox(
                            width: _dayWidth,
                            height: (_lastHour - _firstHour) * _hourHeight,
                            child: Stack(
                              children: [
                                Column(
                                  children: [
                                    for (var hour = _firstHour;
                                        hour < _lastHour;
                                        hour++)
                                      Container(
                                        height: _hourHeight,
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.08),
                                            ),
                                            right: BorderSide(
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.08),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                for (final entry in classes
                                    .where((item) => item.weekday == day))
                                  _classBlock(context, entry),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _classBlock(BuildContext context, ClassEntry entry) {
    final startMinutes = _firstHour * 60;
    final top = (entry.startMinute - startMinutes) / 60 * _hourHeight;
    final height =
        (entry.endMinute - entry.startMinute) / 60 * _hourHeight;
    final metaStyle = TextStyle(
      color: Colors.white.withValues(alpha: 0.9),
      fontSize: 9,
    );

    return Positioned(
      top: top.clamp(0, (_lastHour - _firstHour) * _hourHeight - 24),
      left: 3,
      right: 3,
      height: height < 36 ? 36 : height,
      child: Material(
        color: AppColors.coral.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onLongPress: () => _confirmDelete(context, entry),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${formatClock(entry.startMinute)}–'
                  '${formatClock(entry.endMinute)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: metaStyle,
                ),
                if (entry.room.isNotEmpty)
                  Text(
                    entry.room,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: metaStyle,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ClassEntry entry) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text(
          'Remove ${entry.subject} from '
          '${weekdayNames[entry.weekday - 1]}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (remove == true) onDelete(entry);
  }
}
