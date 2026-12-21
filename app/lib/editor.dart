part of 'app.dart';

class MonthGrid extends StatefulWidget {
  const MonthGrid({
    super.key,
    required this.selected,
    required this.today,
    required this.pick,
    this.journal,
  });
  final DateTime selected, today;
  final ValueChanged<DateTime> pick;
  final Journal? journal;
  @override
  State<MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<MonthGrid> {
  late DateTime month = DateTime.utc(
    widget.selected.year,
    widget.selected.month,
  );
  @override
  void didUpdateWidget(MonthGrid old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      month = DateTime.utc(widget.selected.year, widget.selected.month);
    }
  }

  void jump(int n) {
    final next = DateTime.utc(month.year, month.month + n);
    setState(() => month = next);
    if (widget.journal != null) widget.pick(next);
  }

  @override
  Widget build(BuildContext context) {
    final last = DateTime.utc(month.year, month.month + 1, 0).day;
    final start = month.weekday - 1;
    return Column(
      children: [
        Row(
          children: [
            buttonIcon(
              'Previous month',
              Icons.chevron_left_rounded,
              () => jump(-1),
            ),
            Expanded(
              child: Text(
                '${months[month.month - 1]} ${month.year}',
                textAlign: TextAlign.center,
                style: font(16, 780),
              ),
            ),
            buttonIcon(
              'Next month',
              Icons.chevron_right_rounded,
              () => jump(1),
            ),
          ],
        ),
        Row(
          children: [
            for (final name in weekdays)
              Expanded(
                child: Center(
                  child: FittedBox(
                    child: Text(name, style: font(12, 650, dim)),
                  ),
                ),
              ),
          ],
        ),
        space(5),
        for (var row = 0; row * 7 < last + start; row++)
          Row(
            children: [
              for (var i = 1; i <= 7; i++)
                Expanded(child: cell(i + row * 7 - start, last)),
            ],
          ),
      ],
    );
  }

  Widget cell(int number, int last) {
    if (number < 1 || number > last) return const SizedBox.shrink();
    final d = DateTime.utc(month.year, month.month, number);
    final checked = widget.journal?.done(d) ?? 0;
    final on = widget.selected == d;
    return Semantics(
      selected: on,
      onTap: () => widget.pick(d),
      button: true,
      excludeSemantics: true,
      label:
          '${shortDate(d)} ${d.year}${checked == 0 ? '' : ', $checked done'}',
      child: InkWell(
        onTap: () => widget.pick(d),
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: motion(context, 150),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: on ? ink : Colors.transparent,
                border: d == widget.today
                    ? Border.all(color: on ? ink : rose)
                    : null,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: FittedBox(
                      child: Text(
                        '$number',
                        style: font(14, 670, on ? cream : ink),
                      ),
                    ),
                  ),
                  if (checked > 0)
                    Positioned(
                      bottom: 2,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on ? blush : rose,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef EditResult = ({
  bool remove,
  String title,
  String goal,
  int icon,
  DateTime first,
  Set<int> days,
});

class Editor extends StatefulWidget {
  const Editor({super.key, required this.habit, required this.today});
  final Habit? habit;
  final DateTime today;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  late final title = TextEditingController(text: widget.habit?.title);
  late final goal = TextEditingController(text: widget.habit?.goal);
  late int icon = widget.habit?.icon ?? 0;
  late final days = Set<int>.of(widget.habit?.days ?? allDays);
  late DateTime first = widget.habit?.start ?? widget.today;
  bool showCalendar = false;
  bool get adding => widget.habit == null;
  bool get valid => title.text.trim().isNotEmpty && days.isNotEmpty;
  @override
  void dispose() {
    title.dispose();
    goal.dispose();
    super.dispose();
  }

  void close({bool remove = false}) {
    if (!ModalRoute.of(context)!.isCurrent) return;
    var start = first;
    if (adding && days.isNotEmpty) {
      while (!days.contains(start.weekday)) {
        start = shift(start, 1);
      }
    }
    Navigator.pop<EditResult>(context, (
      remove: remove,
      title: title.text,
      goal: goal.text,
      icon: icon,
      first: start,
      days: days,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height * .93),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              space(10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xffd9cec4),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(21, 5, 11, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        showCalendar
                            ? 'Schedule'
                            : adding
                            ? 'New habit'
                            : 'Edit habit',
                        style: font(24, 800),
                      ),
                    ),
                    buttonIcon(
                      'Close',
                      Icons.close_rounded,
                      () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedSize(
                        duration: motion(context),
                        child: showCalendar
                            ? const SizedBox.shrink()
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextField(
                                    key: const ValueKey('habit-name'),
                                    controller: title,
                                    onChanged: (_) => setState(() {}),
                                    textInputAction: TextInputAction.next,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(48),
                                    ],
                                    decoration: const InputDecoration(
                                      labelText: 'Habit name',
                                      hintText: 'e.g. Practice piano',
                                    ),
                                  ),
                                  space(13),
                                  TextField(
                                    controller: goal,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(65),
                                    ],
                                    decoration: const InputDecoration(
                                      labelText: 'Goal (optional)',
                                      hintText: '15 minutes',
                                    ),
                                  ),
                                  space(19),
                                  Text('Icon', style: font(15, 780)),
                                  space(7),
                                  LayoutBuilder(
                                    builder: (context, constraints) => Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      spacing: constraints.maxWidth >= 352
                                          ? 0
                                          : ((constraints.maxWidth - 4 * 44) /
                                                    4)
                                                .clamp(0, 44),
                                      runSpacing: 4,
                                      children: [
                                        for (var i = 0; i < ideas.length; i++)
                                          Semantics(
                                            button: true,
                                            selected: i == icon,
                                            label: ideas[i].$1,
                                            child: InkWell(
                                              onTap: () =>
                                                  setState(() => icon = i),
                                              borderRadius:
                                                  BorderRadius.circular(17),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  3,
                                                ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    width: 2,
                                                    color: i == icon
                                                        ? ink
                                                        : Colors.transparent,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(17),
                                                ),
                                                child: Stamp(i, size: 34),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  space(18),
                                ],
                              ),
                      ),
                      if (adding) ...[
                        InkWell(
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() => showCalendar = !showCalendar);
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 49),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Start date',
                                    style: font(15, 780),
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    '${shortDate(first)}, ${first.year}',
                                    style: font(14, 690, berry),
                                  ),
                                ),
                                Icon(
                                  showCalendar
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  color: berry,
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: motion(context),
                          child: showCalendar
                              ? MonthGrid(
                                  selected: first,
                                  today: widget.today,
                                  pick: (d) => setState(() {
                                    first = d;
                                    showCalendar = false;
                                  }),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ] else
                        Text(
                          'Schedule changes apply from today. Earlier check-ins stay as they are.',
                          style: font(13, 550, dim),
                        ),
                      space(12),
                      Row(
                        children: [
                          Expanded(child: Text('Repeat', style: font(15, 780))),
                          link(
                            'Daily',
                            () => setState(() => days.addAll(allDays)),
                            color: berry,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          for (var i = 1; i <= 7; i++)
                            Expanded(
                              child: Semantics(
                                checked: days.contains(i),
                                button: true,
                                child: InkWell(
                                  onTap: () => setState(() {
                                    if (!days.remove(i)) days.add(i);
                                  }),
                                  child: Container(
                                    height: 46,
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: days.contains(i) ? blush : hair,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: FittedBox(
                                      child: Text(
                                        weekdays[i - 1],
                                        style: font(
                                          12,
                                          750,
                                          days.contains(i) ? berry : dim,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (days.isEmpty)
                        Text(
                          'Choose at least one weekday.',
                          style: font(13, 650, berry),
                        ),
                      if (!adding) ...[
                        space(17),
                        link('Delete habit', () async {
                          if (await confirm(
                                context,
                                'Delete habit?',
                                'This also removes its check-ins and streak.',
                                'Delete',
                              ) &&
                              mounted) {
                            close(remove: true);
                          }
                        }, color: berry),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 9, 20, 15),
                child: ActionButton(
                  adding ? 'Add habit' : 'Save changes',
                  valid ? () => close() : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
