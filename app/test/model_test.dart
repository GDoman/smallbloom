import 'package:flutter_test/flutter_test.dart';
import 'package:mallow/model.dart';

void main() {
  final friday = DateTime(2026, 3, 27, 23, 59);
  final monday = DateTime(2026, 3, 30, 0, 1);
  late Journal journal;
  setUp(() => journal = Journal());
  test('empty name or empty selection cannot start a profile', () {
    journal.begin('Mila', {}, friday);
    journal.begin('  ', {0}, friday);
    expect(journal.ready, false);
  });
  for (final count in [1, 5]) {
    test('$count distinct starters and idempotent double submit', () {
      final ids = Set<int>.from(List.generate(count, (i) => i));
      journal.begin('  Mila ', ids, friday);
      journal.begin('Other', ids, friday);
      expect(journal.name, 'Mila');
      expect(journal.habits.length, count);
      expect(journal.habits.map((h) => h.id).toSet().length, count);
    });
  }
  test('wrong demo code cannot open an existing profile', () {
    expect(journal.accepts(demoCode), false);
    journal.begin('Mila', {1}, friday);
    expect(journal.accepts('9999'), false);
    expect(journal.accepts(demoCode), true);
  });
  test('empty weekday or name rejected', () {
    expect(() => journal.add('bad', '', 0, friday, {}), throwsArgumentError);
    expect(
      () => journal.add('  ', '', 0, friday, allDays),
      throwsArgumentError,
    );
  });
  test(
    'local spring transition is three calendar days across a 71h weekend',
    () {
      expect(shift(friday, 3), day(monday));
      expect(shift(DateTime(2026, 3, 29, 23, 59), 1), day(monday));
    },
  );
  test('autumn repeated hour and New Year do not duplicate dates', () {
    expect(shift(DateTime(2026, 10, 25, 0, 0), 1), day(DateTime(2026, 10, 26)));
    expect(shift(DateTime(2026, 12, 31, 23, 59), 1), day(DateTime(2027, 1, 1)));
  });
  test('future, not-yet-started and unscheduled check-ins refused', () {
    final h = journal.add('Walk', '', 1, friday, {1, 5});
    for (final d in [shift(friday, -7), shift(friday, 1), shift(monday, 4)]) {
      expect(journal.toggle(h, d, monday), false);
    }
    expect(h.checks, isEmpty);
  });
  test('toggle, undo, redo count only once per civil day', () {
    final h = journal.add('Read', '', 2, friday, allDays);
    journal.toggle(h, friday, friday);
    expect(journal.done(friday), 1);
    journal.toggle(h, day(friday), friday);
    expect(journal.done(friday), 0);
    journal.toggle(h, friday, friday);
    expect(h.checks.length, 1);
  });
  test(
    'streak skips weekends, gives today time, breaks on missed scheduled day',
    () {
      final h = journal.add('Focus', '', 2, friday, {1, 2, 3, 4, 5});
      journal.toggle(h, friday, friday);
      expect(h.streak(monday), 1);
      journal.toggle(h, monday, monday);
      expect(h.streak(monday), 2);
      expect(h.streak(shift(monday, 2)), 0);
    },
  );
  test('schedule revision preserves earlier completions and serializes', () {
    final h = journal.add('Focus', '', 2, friday, allDays);
    journal.toggle(h, friday, friday);
    journal.toggle(h, monday, monday);
    h.edit('Piano', '15 min', 4, {2, 3}, monday);
    expect(journal.done(friday), 1);
    expect(journal.done(monday), 0);
    final copy = Journal.decode(journal.encode()).habits.single;
    expect(copy.title, 'Piano');
    expect(copy.goal, '15 min');
    expect(copy.planned(friday), true);
    expect(copy.planned(monday), false);
    expect(copy.planned(shift(monday, 1)), true);
    expect(copy.checks, {day(friday)});
  });
  test('deleted habit cannot be toggled or reused after restart', () {
    final h = journal.add('Focus', '', 2, friday, allDays);
    journal.habits.remove(h);
    expect(journal.toggle(h, friday, friday), false);
    final copy = Journal.decode(journal.encode());
    expect(copy.add('Read', '', 2, friday, allDays).id, isNot(h.id));
  });
}
