part of 'app.dart';

extension _Welcome on _SessionState {
  Widget welcome() => LayoutBuilder(
    builder: (context, c) {
      // A restored browser tab can briefly report zero width before layout.
      final available = (c.maxWidth - 38).clamp(0.0, 360.0);
      final desired = (c.maxHeight * .38).clamp(195.0, 360.0);
      final size = desired.clamp(0.0, available);
      return centerColumn([
        space(20),
        const Flower(),
        space(c.maxHeight * .055),
        Buddy(size),
        space(16),
        Text(
          'Little habits,\nbig changes.',
          textAlign: TextAlign.center,
          style: font(c.maxWidth < 360 ? 36 : 43, 800).copyWith(height: 1.12),
        ),
        space(18),
        note(
          sampleMode
              ? 'Try a week in Mila’s journal.\nThe data is fictional; make it your own.'
              : 'Pick a few things that feel good.\nSmallbloom will help you keep going.',
        ),
        space(c.maxHeight * .061),
        if (sampleMode)
          ActionButton('Open sample journal', startSample)
        else
          ActionButton('Get started', () => go(PageStep.name)),
        space(14),
        Text(
          sampleMode
              ? 'Sample data  ·  No account'
              : 'Offline demo  ·  No sign-up',
          style: font(12, 600, dim),
        ),
        space(20),
      ]);
    },
  );
  Widget identity(bool returning) => Column(
    children: [
      if (!returning)
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: buttonIcon('Back', Icons.arrow_back_rounded, back),
          ),
        ),
      Expanded(
        child: centerColumn([
          space(16),
          Buddy(MediaQuery.viewInsetsOf(context).bottom > 0 ? 96 : 181),
          space(10),
          Text(
            returning
                ? 'Welcome back,\n${journal.name}!'
                : 'What should we\ncall you?',
            textAlign: TextAlign.center,
            style: font(32, 800),
          ),
          space(12),
          note(
            returning
                ? 'Enter the demo code $demoCode to pick up\nwhere you left off.'
                : 'A nickname is plenty. This demo profile\nstays on your device.',
          ),
          space(28),
          TextField(
            key: ValueKey(returning ? 'pin' : 'alias'),
            controller: returning ? pin : alias,
            keyboardType: returning ? TextInputType.number : TextInputType.name,
            textAlign: returning ? TextAlign.center : TextAlign.start,
            style: font(
              returning ? 23 : 17,
              700,
            ).copyWith(letterSpacing: returning ? 10 : 0),
            inputFormatters: [
              if (returning) FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(returning ? 4 : 20),
            ],
            decoration: InputDecoration(
              labelText: returning ? 'Demo code' : 'Nickname',
              errorText: returning && badCode
                  ? 'Not quite. Try $demoCode.'
                  : null,
            ),
            onChanged: (_) => refreshForm(),
            onSubmitted: (_) {
              if (returning) {
                unlock();
              } else if (alias.text.trim().isNotEmpty) {
                go(PageStep.choose);
              }
            },
          ),
          space(18),
          ActionButton(
            returning ? 'Open Smallbloom' : 'Continue',
            returning
                ? unlock
                : alias.text.trim().isEmpty
                ? null
                : () => go(PageStep.choose),
          ),
          if (returning) link('Reset demo', reset, color: dim),
          space(20),
        ]),
      ),
    ],
  );
  Widget picker() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: buttonIcon('Back', Icons.arrow_back_rounded, back),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          children: [
            heading('Pick your habits'),
            space(9),
            Text(
              'Start small. You can change these later.',
              style: font(14, 550, dim),
            ),
            space(22),
            for (var i = 0; i < ideas.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Semantics(
                  checked: choices.contains(i),
                  button: true,
                  child: AnimatedContainer(
                    duration: motion(context, 180),
                    decoration: BoxDecoration(
                      color: choices.contains(i)
                          ? const Color(0xfffff0ef)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: choices.contains(i)
                            ? const Color(0xffedacb8)
                            : hair,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => toggleChoice(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 14,
                        ),
                        child: Row(
                          children: [
                            Stamp(i, size: 42),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Text(ideas[i].$1, style: font(16, 720)),
                            ),
                            const SizedBox(width: 7),
                            Tick(choices.contains(i)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            space(12),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
        child: ActionButton(
          'Start tracking (${choices.length})',
          choices.isEmpty ? null : start,
        ),
      ),
    ],
  );
}
