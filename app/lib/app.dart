import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model.dart';
import 'mascot.dart';
part 'ui.dart';
part 'welcome.dart';
part 'home.dart';
part 'editor.dart';

const storeKey = 'mallow-v1';
const publicSampleBuild = bool.fromEnvironment('PUBLIC_SAMPLE');
const publicStoreKey = 'smallbloom-sample-journal-v1';
Future<void> boot() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SharedPreferencesAsync();
  const key = publicSampleBuild ? publicStoreKey : storeKey;
  var journal = Journal();
  var failed = false;
  try {
    final raw = await store.getString(key);
    if (raw != null) journal = Journal.decode(raw);
  } catch (_) {
    failed = true;
  }
  runApp(
    Mallow(
      journal: journal,
      save: (raw) => store.setString(key, raw),
      failed: failed,
      sampleMode: publicSampleBuild,
    ),
  );
}

class Mallow extends StatelessWidget {
  const Mallow({
    super.key,
    required this.journal,
    this.save,
    this.failed = false,
    this.sampleMode = false,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;
  final Journal journal;
  final DateTime Function() now;
  final Future<void> Function(String)? save;
  final bool failed;
  final bool sampleMode;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Smallbloom',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: rose,
        primary: berry,
        surface: cream,
      ),
      scaffoldBackgroundColor: cream,
      fontFamily: 'Jakarta',
      splashFactory: InkSparkle.splashFactory,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 17,
        ),
        labelStyle: font(15, 560, dim),
        hintStyle: font(15, 500, dim),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: hair),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17)),
      ),
    ),
    home: Session(app: this),
  );
}

class Session extends StatefulWidget {
  const Session({super.key, required this.app});
  final Mallow app;
  @override
  State<Session> createState() => _SessionState();
}

enum PageStep { hello, name, choose, unlock, home }

class _SessionState extends State<Session> with WidgetsBindingObserver {
  late Journal journal = widget.app.journal;
  bool get sampleMode => widget.app.sampleMode;
  late PageStep step = !journal.ready
      ? PageStep.hello
      : sampleMode
      ? PageStep.home
      : PageStep.unlock;
  final alias = TextEditingController(text: 'Mila');
  final pin = TextEditingController();
  final choices = <int>{};
  late bool saveError = widget.app.failed;
  bool badCode = false;
  late DateTime today = day(widget.app.now());
  late DateTime selected = today;
  int tab = 0;
  late Timer timer;
  Future<void> writes = Future.value();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(seconds: 15), (_) => rollover());
  }

  void rollover() {
    final fresh = day(widget.app.now());
    if (fresh != today) {
      setState(() {
        if (selected == today) selected = fresh;
        today = fresh;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) rollover();
  }

  @override
  void dispose() {
    timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    alias.dispose();
    pin.dispose();
    super.dispose();
  }

  void save() {
    final raw = journal.encode();
    writes = writes.then((_) async {
      try {
        await widget.app.save?.call(raw);
        if (mounted && saveError) setState(() => saveError = false);
      } catch (_) {
        if (mounted) setState(() => saveError = true);
      }
    });
  }

  void change(VoidCallback action) {
    setState(action);
    HapticFeedback.selectionClick();
    save();
  }

  void go(PageStep target) {
    FocusScope.of(context).unfocus();
    setState(() {
      step = target;
      badCode = false;
      pin.clear();
      tab = 0;
      today = day(widget.app.now());
      selected = today;
    });
  }

  Future<void> reset() async {
    if (await confirm(
          context,
          'Reset this demo?',
          sampleMode
              ? 'This clears changes saved in this browser. You can reopen the sample journal.'
              : 'Your local profile, habits and check-ins will be removed from this device.',
          'Reset',
        ) &&
        mounted) {
      journal = Journal();
      choices.clear();
      alias.text = 'Mila';
      save();
      go(PageStep.hello);
    }
  }

  void startSample() {
    if (journal.ready) return;
    journal = Journal.sample(widget.app.now());
    save();
    go(PageStep.home);
  }

  void unlock() {
    if (journal.accepts(pin.text)) {
      go(PageStep.home);
    } else {
      setState(() => badCode = true);
    }
  }

  void refreshForm() => setState(() => badCode = false);
  void toggleChoice(int i) {
    setState(() {
      if (!choices.remove(i)) choices.add(i);
    });
    HapticFeedback.selectionClick();
  }

  void pickDate(DateTime d) => setState(() => selected = d);
  void start() {
    if (choices.isEmpty || journal.ready) return;
    journal.begin(alias.text, choices, widget.app.now());
    save();
    go(PageStep.home);
  }

  void back() {
    if (step == PageStep.choose) {
      go(PageStep.name);
    } else if (step == PageStep.name) {
      go(PageStep.hello);
    } else if (tab != 0) {
      selectTab(0);
    }
  }

  void selectTab(int index) {
    setState(() {
      tab = index;
      if (tab == 0) selected = today;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canPop = step != PageStep.choose && step != PageStep.name && tab == 0;
    final page = switch (step) {
      PageStep.hello => welcome(),
      PageStep.name => identity(false),
      PageStep.choose => picker(),
      PageStep.unlock => identity(true),
      PageStep.home => dashboard(),
    };
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (popped, result) {
        if (!popped) back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                children: [
                  if (saveError)
                    Text(
                      'Device storage unavailable. Changes may not persist.',
                      style: font(13, 650, berry),
                    ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: motion(context, 220),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(.03, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(key: ValueKey(step), child: page),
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
