import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mallow/app.dart';
import 'package:mallow/mascot.dart';
import 'package:mallow/model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('Jakarta')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'));
    await loader.load();
  });
  final now = DateTime(2026, 3, 27, 23, 59);
  Future<void> wait(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.pump();
  }

  Future<void> hit(WidgetTester t, Finder f) async {
    if (f.last.hitTestable().evaluate().isEmpty) {
      await t.ensureVisible(f.last);
    }
    await t.pump();
    await t.tap(f.last);
    await wait(t);
  }

  void screen(WidgetTester t, Size s) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = s;
    t.view.padding = const FakeViewPadding(top: 22, bottom: 15);
    addTearDown(t.view.reset);
  }

  for (final size in [const Size(320, 640), const Size(412, 915)]) {
    testWidgets('onboard, 0/1/5, check-in, undo and navigation at $size', (
      t,
    ) async {
      screen(t, size);
      final j = Journal();
      await t.pumpWidget(Mallow(journal: j, now: () => now));
      await hit(t, find.text('Get started'));
      await hit(t, find.text('Continue'));
      expect(
        t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      for (var i = 0; i < 5; i++) {
        await hit(t, find.text(ideas[i].$1));
        expect(find.text('Start tracking (${i + 1})'), findsOneWidget);
      }
      await hit(t, find.text('Start tracking (5)'));
      expect(find.text('0 of 5 habits done'), findsOneWidget);
      final first = find.byKey(const ValueKey('check-1'));
      await hit(t, first);
      expect(find.text('1 of 5 habits done'), findsOneWidget);
      await hit(t, first);
      expect(find.text('0 of 5 habits done'), findsOneWidget);
      await hit(t, find.text('Calendar'));
      await hit(t, find.byTooltip('Next month'));
      expect(find.text('April 2026'), findsOneWidget);
      await hit(t, find.text('Progress'));
      expect(find.text('0 of 5 completed'), findsOneWidget);
      await hit(t, find.text('Profile'));
      expect(find.text('Mila'), findsOneWidget);
      await t.binding.handlePopRoute();
      await wait(t);
      expect(find.text('My habits'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
    testWidgets(
      'edit sheet, keyboard inset, start date, days, rename and delete at $size',
      (t) async {
        screen(t, size);
        final j = Journal()..begin('Mila', {0}, now);
        await t.pumpWidget(Mallow(journal: j, now: () => now));
        await t.enterText(find.byType(TextField), demoCode);
        await hit(t, find.text('Open Smallbloom'));
        await hit(t, find.byTooltip('Add habit'));
        final title = find.byKey(const ValueKey('habit-name'));
        await t.enterText(title, 'A rather long name for a little habit today');
        t.view.viewInsets = const FakeViewPadding(bottom: 250);
        await wait(t);
        expect(t.takeException(), isNull);
        t.view.resetViewInsets();
        await wait(t);
        await hit(t, find.text('Start date'));
        await hit(t, find.text('28').last);
        await hit(t, find.text('Sun').last);
        await hit(t, find.text('Add habit'));
        expect(j.habits.length, 2);
        expect(j.habits.last.start, DateTime.utc(2026, 3, 28));
        expect(j.habits.last.days.contains(7), false);
        await hit(t, find.text(j.habits.last.title));
        await t.enterText(title, 'Write a song');
        await hit(t, find.text('Save changes'));
        expect(j.habits.last.title, 'Write a song');
        await hit(t, find.text('Write a song'));
        await hit(t, find.text('Delete habit'));
        await hit(t, find.text('Delete'));
        expect(j.habits.length, 1);
        expect(t.takeException(), isNull);
      },
    );
  }
  testWidgets('demo code state, reset, keyboard submit and midnight rollover', (
    t,
  ) async {
    var date = now;
    final j = Journal()..begin('Luna', {0}, now);
    await t.pumpWidget(Mallow(journal: j, now: () => date));
    await t.enterText(find.byType(TextField), '2222');
    await hit(t, find.text('Open Smallbloom'));
    expect(find.textContaining('Not quite'), findsOneWidget);
    await t.enterText(find.byType(TextField), demoCode);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await wait(t);
    expect(find.text('March 27'), findsOneWidget);
    date = DateTime(2026, 3, 28);
    await t.pump(const Duration(seconds: 16));
    await wait(t);
    expect(find.text('March 28'), findsOneWidget);
    await hit(t, find.text('Profile'));
    await hit(t, find.text('Reset demo'));
    await hit(t, find.text('Reset'));
    expect(find.text('Get started'), findsOneWidget);
  });
  testWidgets('reduced motion stops mascot clock, background pauses it', (
    t,
  ) async {
    Widget host(bool reduced) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: const Center(child: Buddy(150)),
    );
    await t.pumpWidget(host(false));
    final paint =
        t.widget<CustomPaint>(find.byType(CustomPaint)).painter! as BuddyPaint;
    final clock = paint.clock as AnimationController;
    expect(clock.isAnimating, true);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    expect(clock.isAnimating, false);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(clock.isAnimating, true);
    await t.pumpWidget(host(true));
    expect(clock.isAnimating, false);
    expect(clock.value, .55);
  });

  testWidgets('large text and safe areas keep controls reachable at 320 px', (
    t,
  ) async {
    screen(t, const Size(320, 640));
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final j = Journal()..begin('Mila', {0, 1, 2, 3, 4}, now);
    await t.pumpWidget(Mallow(journal: j, now: () => now));
    await t.enterText(find.byType(TextField), demoCode);
    await hit(t, find.text('Open Smallbloom'));
    await hit(t, find.byTooltip('Add habit'));
    await hit(t, find.text('Start date'));
    await hit(t, find.byTooltip('Close'));
    await hit(t, find.text('Calendar'));
    await hit(t, find.text('Progress'));
    await hit(t, find.text('Profile'));
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'public sample opens in one tap, resumes, resets without identity',
    (t) async {
      screen(t, const Size(393, 852));
      String? saved;
      Future<void> persist(String value) async {
        saved = value;
      }

      await t.pumpWidget(
        Mallow(
          journal: Journal(),
          now: () => now,
          save: persist,
          sampleMode: true,
        ),
      );
      expect(find.byType(TextField), findsNothing);
      await hit(t, find.text('Open sample journal'));
      expect(find.text('2 of 5 habits done'), findsOneWidget);
      expect(Journal.decode(saved!).habits.length, 5);
      expect(Journal.decode(saved!).done(shift(now, -1)), 3);
      await t.pumpWidget(
        Mallow(
          key: const ValueKey('reload'),
          journal: Journal.decode(saved!),
          now: () => now,
          save: persist,
          sampleMode: true,
        ),
      );
      await wait(t);
      expect(find.text('2 of 5 habits done'), findsOneWidget);
      await hit(t, find.text('Profile'));
      expect(find.text('Lock demo'), findsNothing);
      final reset = find.text('Reset demo');
      if (reset.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          reset,
          130,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await hit(t, reset);
      await hit(t, find.text('Reset'));
      expect(Journal.decode(saved!).ready, false);
      expect(find.text('Open sample journal'), findsOneWidget);
    },
  );
}
