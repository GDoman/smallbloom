part of 'app.dart';

const destinations = [
  ('Today', Icons.wb_sunny_outlined, Icons.wb_sunny_rounded),
  ('Calendar', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
  ('Progress', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
  ('Profile', Icons.person_outline_rounded, Icons.person_rounded),
];

extension _Dashboard on _SessionState {
  Widget dashboard() => Column(
    children: [
      Expanded(
        child: AnimatedSwitcher(
          duration: motion(context, 150),
          child: ListView(
            key: ValueKey(tab),
            padding: const EdgeInsets.fromLTRB(21, 24, 21, 24),
            children: switch (tab) {
              0 => todayPage(),
              1 => calendar(),
              2 => progress(),
              _ => profile(),
            },
          ),
        ),
      ),
      DecoratedBox(
        decoration: const BoxDecoration(
          color: cream,
          border: Border(top: BorderSide(color: hair)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 9, 5, 12),
          child: Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Semantics(
                    selected: tab == i,
                    button: true,
                    child: InkWell(
                      onTap: () => selectTab(i),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            Icon(
                              i == tab
                                  ? destinations[i].$3
                                  : destinations[i].$2,
                              color: i == tab ? berry : dim,
                              size: 24,
                            ),
                            space(5),
                            Text(
                              destinations[i].$1,
                              style: font(
                                11,
                                i == tab ? 800 : 600,
                                i == tab ? berry : dim,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
  List<Widget> todayPage() {
    final due = journal.forDate(selected);
    final done = journal.done(selected);
    final small = MediaQuery.sizeOf(context).width < 360;
    final caption = done == due.length && done > 0
        ? 'All done!'
        : done > 0
        ? 'Nice work!'
        : due.isEmpty
        ? 'Take it easy'
        : 'A fresh start';
    return [
      Row(
        children: [
          Expanded(
            child: heading(selected == today ? 'Today' : shortDate(selected)),
          ),
          if (selected != today)
            link('Today', () => pickDate(today))
          else
            Text(
              '${months[selected.month - 1]} ${selected.day}',
              style: font(14, 650, dim),
            ),
        ],
      ),
      space(16),
      Row(
        children: [
          for (var i = 0; i < 7; i++)
            dateChip(shift(selected, 1 - selected.weekday + i)),
        ],
      ),
      space(20),
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: blush,
        ),
        padding: EdgeInsets.fromLTRB(small ? 15 : 19, 10, 7, 10),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(caption, style: font(small ? 19 : 22, 800)),
                    space(5),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        due.isEmpty
                            ? 'A little time off'
                            : '$done of ${due.length} habits done',
                        style: font(13, 650, const Color(0xff75434e)),
                      ),
                    ),
                    space(14),
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: due.isEmpty ? 0 : done / due.length,
                      ),
                      duration: motion(context, 360),
                      curve: Curves.easeOutCubic,
                      builder: (ctx, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        color: rose,
                        backgroundColor: const Color(0xfffff7f6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Buddy(small ? 91 : 123),
          ],
        ),
      ),
      space(19),
      Row(
        children: [
          Expanded(child: Text('My habits', style: font(22, 800))),
          buttonIcon(
            'Add habit',
            Icons.add_rounded,
            () => editHabit(),
            filled: true,
          ),
        ],
      ),
      space(9),
      ...rows(selected),
    ];
  }

  Widget dateChip(DateTime d) {
    final on = selected == d;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        onTap: () => pickDate(d),
        label: '${weekdays[d.weekday - 1]}, ${shortDate(d)}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => pickDate(d),
          child: AnimatedContainer(
            duration: motion(context, 175),
            padding: const EdgeInsets.symmetric(vertical: 11),
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: on ? ink : Colors.transparent,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              children: [
                FittedBox(
                  child: Text(
                    weekdays[d.weekday - 1],
                    style: font(11, 650, on ? cream : dim),
                  ),
                ),
                space(7),
                FittedBox(
                  child: Text(
                    '${d.day}',
                    style: font(16, 780, on ? cream : ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> rows(DateTime d) {
    final due = journal.forDate(d);
    if (due.isEmpty) {
      return [
        space(25),
        note(
          journal.habits.isEmpty
              ? 'No habits yet. Add one to start.'
              : 'Nothing scheduled for this day.',
        ),
      ];
    }
    return [
      if (d.isAfter(today))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            'Check in when this day arrives.',
            style: font(13, 600, dim),
          ),
        ),
      for (final h in due) habitRow(h, d),
    ];
  }

  Widget habitRow(
    Habit h,
    DateTime d, {
    String? subtitle,
    bool manage = false,
  }) {
    final complete = h.checks.contains(d), future = d.isAfter(today);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: hair)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              hint: 'Edit habit',
              child: InkWell(
                onTap: () => editHabit(h),
                borderRadius: BorderRadius.circular(15),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Stamp(h.icon),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.title, style: font(16, 750)),
                            space(4),
                            Text(
                              subtitle ??
                                  (h.goal.isEmpty
                                      ? repeatLabel(h.days)
                                      : h.goal),
                              style: font(13, 580, dim),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (manage)
            buttonIcon(
              'Edit ${h.title}',
              Icons.chevron_right_rounded,
              () => editHabit(h),
            )
          else if (future)
            const SizedBox(
              width: 48,
              child: Icon(Icons.schedule_rounded, size: 23, color: dim),
            )
          else
            Semantics(
              label: 'Check in: ${h.title}',
              checked: complete,
              button: true,
              child: InkWell(
                key: ValueKey('check-${h.id}'),
                borderRadius: BorderRadius.circular(24),
                onTap: () =>
                    change(() => journal.toggle(h, d, widget.app.now())),
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(child: Tick(complete)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> calendar() => [
    heading('Calendar'),
    space(14),
    MonthGrid(
      selected: selected,
      today: today,
      pick: pickDate,
      journal: journal,
    ),
    space(21),
    Row(
      children: [
        Expanded(
          child: Text(
            '${weekdays[selected.weekday - 1]}, ${shortDate(selected)}',
            style: font(21, 800),
          ),
        ),
        link('Today', () => pickDate(today)),
      ],
    ),
    ...rows(selected),
  ];
  List<Widget> progress() {
    final dates = List.generate(7, (i) => shift(today, i - 6));
    final done = dates.fold(0, (n, d) => n + journal.done(d));
    final total = dates.fold(0, (n, d) => n + journal.forDate(d).length);
    return [
      heading('Progress'),
      space(10),
      Text('Last 7 days', style: font(15, 600, dim)),
      space(18),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: blush,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$done of $total completed', style: font(21, 800)),
            space(23),
            Row(
              children: [
                for (final d in dates)
                  Expanded(
                    child: Semantics(
                      label:
                          '${shortDate(d)}, ${journal.done(d)} of ${journal.forDate(d).length}',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          Container(
                            width: 18,
                            height: 85,
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.bottomCenter,
                            child: AnimatedContainer(
                              duration: motion(context),
                              width: 18,
                              height: journal.forDate(d).isEmpty
                                  ? 0
                                  : 85 *
                                        journal.done(d) /
                                        journal.forDate(d).length,
                              decoration: BoxDecoration(
                                color: rose,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          space(10),
                          FittedBox(
                            child: Text(
                              weekdays[d.weekday - 1],
                              style: font(11, 670, berry),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      space(27),
      Text('Current streaks', style: font(22, 800)),
      space(5),
      Text('Only scheduled days count.', style: font(13, 560, dim)),
      space(8),
      if (journal.habits.isEmpty) note('Add a habit in Today to get started.'),
      for (final h in journal.habits)
        habitRow(
          h,
          today,
          manage: true,
          subtitle:
              '${h.streak(today)} ${h.streak(today) == 1 ? 'day' : 'days'} in a row',
        ),
    ];
  }

  List<Widget> profile() => [
    heading('Profile'),
    space(12),
    const Center(child: Buddy(136)),
    Text(journal.name, style: font(26, 800), textAlign: TextAlign.center),
    space(6),
    note(
      sampleMode
          ? 'Fictional profile  ·  Saved in this browser'
          : 'Local demo  ·  Code $demoCode',
    ),
    space(22),
    Row(
      children: [
        Expanded(child: Text('Manage habits', style: font(21, 800))),
        buttonIcon(
          'Add habit',
          Icons.add_rounded,
          () => editHabit(),
          filled: true,
        ),
      ],
    ),
    space(5),
    for (final h in journal.habits)
      habitRow(
        h,
        today,
        manage: true,
        subtitle:
            '${h.start.isAfter(today) ? 'From ${shortDate(h.start)} · ' : ''}${repeatLabel(h.days)}',
      ),
    space(25),
    if (!sampleMode) ...[
      ActionButton('Lock demo', () => go(PageStep.unlock)),
      space(5),
    ],
    link('Reset demo', reset, color: berry),
  ];
  Future<void> editHabit([Habit? habit]) async {
    final result = await showModalBottomSheet<EditResult>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: cream,
      constraints: const BoxConstraints(maxWidth: 540),
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => Editor(habit: habit, today: today),
    );
    if (!mounted || result == null) return;
    change(() {
      if (result.remove) {
        journal.habits.remove(habit);
      } else if (habit == null) {
        journal.add(
          result.title,
          result.goal,
          result.icon,
          result.first,
          result.days,
        );
        if (tab == 0) selected = result.first;
      } else {
        habit.edit(result.title, result.goal, result.icon, result.days, today);
      }
    });
  }
}
