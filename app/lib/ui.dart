part of 'app.dart';

const cream = Color(0xFFFFFCF6);
const ink = Color(0xff2b2321);
const dim = Color(0xff756760);
const rose = Color(0xffd85a78);
const blush = Color(0xffffdfe2);
const berry = Color(0xff91334d);
const hair = Color(0xffeee6dc);
const dark = Color(0xff292322);

TextStyle font(double size, [int weight = 600, Color color = ink]) => TextStyle(
  color: color,
  fontFamily: 'Jakarta',
  fontSize: size,
  height: 1.26,
  fontVariations: [FontVariation('wght', weight.toDouble())],
  letterSpacing: size > 26 ? -size * .042 : -size * .015,
);
Widget space(double height) => SizedBox(height: height);
Duration motion(BuildContext context, [int ms = 230]) =>
    Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : ms);

class ActionButton extends StatelessWidget {
  const ActionButton(this.label, this.action, {super.key, this.danger = false});
  final String label;
  final VoidCallback? action;
  final bool danger;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: action,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
        backgroundColor: danger ? berry : dark,
        disabledBackgroundColor: hair,
        disabledForegroundColor: dim,
        minimumSize: const Size(0, 57),
        textStyle: font(16, 750),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}

class Stamp extends StatelessWidget {
  const Stamp(this.icon, {super.key, this.size = 46});
  final int icon;
  final double size;
  static const styles = [
    (Icons.water_drop_rounded, 0xffdbedf9, 0xff3078a2),
    (Icons.directions_walk_rounded, 0xffffe6c6, 0xffab5d28),
    (Icons.menu_book_rounded, 0xffdfeee1, 0xff377454),
    (Icons.self_improvement_rounded, 0xffeae3fb, 0xff8062a4),
    (Icons.edit_rounded, 0xffffdee4, 0xffb34461),
    (Icons.bedtime_rounded, 0xffe3e5fb, 0xff52609f),
    (Icons.accessibility_new_rounded, 0xffffeadb, 0xffb85427),
    (Icons.eco_rounded, 0xffedefc9, 0xff5b7618),
  ];
  @override
  Widget build(BuildContext context) {
    final s = styles[icon];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Color(s.$2),
        borderRadius: BorderRadius.circular(size * .34),
      ),
      alignment: Alignment.center,
      child: Icon(s.$1, color: Color(s.$3), size: size * .54),
    );
  }
}

class Tick extends StatelessWidget {
  const Tick(this.on, {super.key});
  final bool on;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: motion(context, 150),
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? rose : Colors.transparent,
      border: Border.all(
        width: 1.8,
        color: on ? rose : const Color(0xffbbaea4),
      ),
    ),
    alignment: Alignment.center,
    child: AnimatedScale(
      scale: on ? 1 : 0,
      duration: motion(context, 205),
      curve: Curves.easeOutBack,
      child: const Icon(Icons.check_rounded, size: 19, color: Colors.white),
    ),
  );
}

class Flower extends StatelessWidget {
  const Flower({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.local_florist_rounded, color: rose, size: 26),
      const SizedBox(width: 5),
      Text('smallbloom', style: font(26, 800).copyWith(letterSpacing: -1.25)),
    ],
  );
}

Widget heading(String text) => Text(text, style: font(34, 800));
Widget note(String text) => Text(
  text,
  style: font(14, 550, dim).copyWith(height: 1.5),
  textAlign: TextAlign.center,
);
Widget link(String text, VoidCallback onTap, {Color color = ink}) => TextButton(
  onPressed: onTap,
  style: TextButton.styleFrom(
    foregroundColor: color,
    minimumSize: const Size(48, 48),
    textStyle: font(14, 700),
  ),
  child: Text(text),
);
Widget buttonIcon(
  String label,
  IconData icon,
  VoidCallback onTap, {
  bool filled = false,
}) => IconButton(
  tooltip: label,
  onPressed: onTap,
  style: IconButton.styleFrom(
    minimumSize: const Size.square(46),
    backgroundColor: filled ? ink : Colors.transparent,
    foregroundColor: filled ? Colors.white : ink,
  ),
  icon: Icon(icon, size: filled ? 25 : 22),
);
Widget centerColumn(List<Widget> children) => LayoutBuilder(
  builder: (context, c) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: c.maxHeight),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      ),
    ),
  ),
);

Future<bool> confirm(
  BuildContext context,
  String title,
  String description,
  String yes,
) => showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
    backgroundColor: cream,
    title: Text(title, style: font(23, 800)),
    content: Text(description, style: font(15, 500, dim)),
    actions: [
      link('Cancel', () => Navigator.pop(ctx, false)),
      link(yes, () => Navigator.pop(ctx, true), color: berry),
    ],
  ),
).then((v) => v ?? false);
