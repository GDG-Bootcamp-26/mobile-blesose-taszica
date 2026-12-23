//  One class in the weekly timetable.
// Weekday uses 1 for Monday to 5 for Friday. Start and end times are
//  minutes after midnight.
class ClassEntry {
  const ClassEntry({
    required this.id,
    required this.subject,
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
    this.room = '',
  });

  factory ClassEntry.fromJson(Map<String, dynamic> json) => ClassEntry(
        id: json['id'] as int,
        subject: json['subject'] as String,
        weekday: json['weekday'] as int,
        startMinute: json['startMinute'] as int,
        endMinute: json['endMinute'] as int,
        room: json['room'] as String? ?? '',
      );

  final int id;
  final String subject;
  final int weekday;
  final int startMinute;
  final int endMinute;
  final String room;

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'weekday': weekday,
        'startMinute': startMinute,
        'endMinute': endMinute,
        'room': room,
      };

}

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
];

const List<String> _weekdayShortNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

String weekdayShortName(int weekday) => _weekdayShortNames[weekday - 1];
