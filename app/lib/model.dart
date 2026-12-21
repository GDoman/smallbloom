import 'dart:convert';

// Ordinal civil dates: extract device-local calendar fields before UTC arithmetic.
// UTC here represents a date, NOT midnight as an instant in the user's zone.
DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
DateTime shift(DateTime date, int days) => day(date).add(Duration(days: days));
const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const allDays = {1, 2, 3, 4, 5, 6, 7};
const demoCode = '2468';
const ideas = [
  ('Drink water', '8 glasses'),
  ('Morning walk', '15 minutes'),
  ('Read a book', '10 pages'),
  ('Meditate', '5 minutes'),
  ('Write a journal', 'One good thing'),
  ('Get to bed early', 'Before 11 pm'),
  ('Stretch', '10 minutes'),
  ('Water plants', 'Check the soil'),
];
String shortDate(DateTime d) =>
    '${months[d.month - 1].substring(0, 3)} ${d.day}';
String repeatLabel(Set<int> days) {
  if (days.length == 7) return 'Every day';
  if (days.length == 5 && !days.contains(6) && !days.contains(7)) {
    return 'Weekdays';
  }
  if (days.length == 2 && days.containsAll({6, 7})) return 'Weekends';
  return (days.toList()..sort()).map((d) => weekdays[d - 1]).join(', ');
}

class Habit {
  Habit(
    this.id,
    this.title,
    this.goal,
    this.icon,
    DateTime start,
    Set<int> days,
  ) : schedule = {day(start): Set.of(days)};
  final int id;
  String title, goal;
  int icon;
  final Map<DateTime, Set<int>> schedule;
  final checks = <DateTime>{};
  DateTime get start => schedule.keys.first;
  Set<int> get days => schedule.values.last;
  bool planned(DateTime date) {
    final d = day(date);
    if (d.isBefore(start)) return false;
    final entry = schedule.keys.lastWhere((k) => !k.isAfter(d));
    return schedule[entry]!.contains(d.weekday);
  }

  int streak(DateTime now) {
    var d = day(now);
    if (!checks.contains(d)) d = shift(d, -1);
    var n = 0;
    while (!d.isBefore(start)) {
      if (planned(d)) {
        if (!checks.contains(d)) break;
        n++;
      }
      d = shift(d, -1);
    }
    return n;
  }

  void edit(
    String name,
    String note,
    int symbol,
    Set<int> repeat,
    DateTime date,
  ) {
    if (repeat.isEmpty || name.trim().isEmpty) return;
    title = name.trim();
    goal = note.trim();
    icon = symbol;
    final from = day(date).isBefore(start) ? start : day(date);
    schedule.removeWhere((k, _) => !k.isBefore(from));
    schedule[from] = Set.of(repeat);
    checks.removeWhere((k) => !planned(k));
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'goal': goal,
    'icon': icon,
    'schedule': schedule.map(
      (k, v) => MapEntry(k.toIso8601String(), v.toList()),
    ),
    'checks': checks.map((k) => k.toIso8601String()).toList(),
  };
  factory Habit.fromJson(Map<String, dynamic> json) {
    final calendar = (json['schedule'] as Map).map(
      (k, v) => MapEntry(DateTime.parse(k), Set<int>.from(v)),
    );
    return Habit(
        json['id'],
        json['title'],
        json['goal'],
        json['icon'],
        calendar.keys.first,
        calendar.values.first,
      )
      ..schedule.addAll(calendar)
      ..checks.addAll((json['checks'] as List).map((e) => DateTime.parse(e)));
  }
}

class Journal {
  String name = '';
  final habits = <Habit>[];
  int _serial = 0;
  bool get ready => name.isNotEmpty;
  bool accepts(String code) => ready && code == demoCode;
  void begin(String alias, Set<int> choices, DateTime date) {
    if (ready || choices.isEmpty || alias.trim().isEmpty) return;
    name = alias.trim();
    for (final i in choices) {
      add(ideas[i].$1, ideas[i].$2, i, date, allDays);
    }
  }

  Habit add(
    String title,
    String note,
    int icon,
    DateTime first,
    Set<int> repeat,
  ) {
    if (title.trim().isEmpty || repeat.isEmpty) {
      throw ArgumentError('A name and a schedule are required.');
    }
    final h = Habit(++_serial, title.trim(), note.trim(), icon, first, repeat);
    habits.add(h);
    return h;
  }

  List<Habit> forDate(DateTime when) =>
      habits.where((h) => h.planned(when)).toList();
  int done(DateTime date) =>
      forDate(date).where((h) => h.checks.contains(day(date))).length;
  bool toggle(Habit h, DateTime date, DateTime now) {
    final d = day(date);
    if (!habits.contains(h) || d.isAfter(day(now)) || !h.planned(d)) {
      return false;
    }
    if (!h.checks.remove(d)) h.checks.add(d);
    return true;
  }

  String encode() =>
      jsonEncode({'name': name, 'id': _serial, 'habits': habits});
  factory Journal.decode(String raw) {
    final j = jsonDecode(raw);
    return Journal()
      ..name = j['name']
      .._serial = j['id']
      ..habits.addAll((j['habits'] as List).map((e) => Habit.fromJson(e)));
  }

  /// A fixed fictional set, anchored to the visitor’s civil date.
  factory Journal.sample(DateTime now) {
    final journal = Journal()..begin('Mila', {0, 1, 2, 3, 4}, shift(now, -6));
    const completed = [
      {0, 2, 4},
      {0, 1},
      {0, 1, 2, 3},
      {1, 2, 4},
      {0, 2},
      {0, 1, 3},
      {0, 2},
    ];
    for (var i = 0; i < completed.length; i++) {
      for (final habit in completed[i]) {
        journal.toggle(journal.habits[habit], shift(now, i - 6), now);
      }
    }
    return journal;
  }
  Journal();
}
