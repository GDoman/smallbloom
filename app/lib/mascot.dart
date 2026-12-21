import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Hand-built layers rather than a looping video: a short typing burst,
/// a pause to glance up, then back to the laptop.
class Buddy extends StatefulWidget {
  const Buddy(this.size, {super.key, this.animate = true});
  final double size;
  final bool animate;
  @override
  State<Buddy> createState() => _BuddyState();
}

class _BuddyState extends State<Buddy>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7200),
  );
  bool active = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(Buddy oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (mounted) sync();
  }

  void sync() {
    if (active &&
        widget.animate &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!clock.isAnimating) clock.repeat();
    } else {
      clock.stop();
      if (MediaQuery.disableAnimationsOf(context)) clock.value = 0.55;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size(widget.size, widget.size * .86),
      painter: BuddyPaint(clock),
    ),
  );
}

class BuddyPaint extends CustomPainter {
  BuddyPaint(this.clock) : super(repaint: clock);
  final Animation<double> clock;
  @override
  bool shouldRepaint(BuddyPaint old) => old.clock != clock;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 300);
    final t = clock.value;
    double pulse(double center, double range) =>
        math.max(0, 1 - (t - center).abs() / range);
    final glance = Curves.easeInOut.transform(
      (pulse(.57, .21) * 3).clamp(0, 1),
    );
    final blink = 1 - .91 * math.max(pulse(.21, .016), pulse(.68, .015));
    final tap = (1 - glance) * math.sin(t * math.pi * 49);
    final bounce = math.sin(t * math.pi * 4);
    Paint color(int n) => Paint()..color = Color(n);
    Paint gradient(Rect r, List<int> colors, {bool linear = false}) {
      final cs = colors.map((n) => Color(n)).toList();
      final Gradient g = linear
          ? LinearGradient(
              colors: cs,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : RadialGradient(
              colors: cs,
              center: const Alignment(-.22, -.43),
              radius: .81,
            );
      return Paint()..shader = g.createShader(r);
    }

    void oval(
      double x,
      double y,
      double w,
      double h,
      List<int> colors, {
      double angle = 0,
    }) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      final r = Rect.fromCenter(center: Offset.zero, width: w, height: h);
      c.drawOval(r, gradient(r, colors));
      c.restore();
    }

    void line(Path p, double width, int col) => c.drawPath(
      p,
      color(col)
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    void sparkle(double x, double y, double radius, int col) {
      c.save();
      c.translate(x, y);
      c.scale(radius);
      final p = Path()
        ..moveTo(0, -1.2)
        ..quadraticBezierTo(.12, -.14, 1, 0)
        ..quadraticBezierTo(.12, .14, 0, 1.2)
        ..quadraticBezierTo(-.12, .14, -1, 0)
        ..quadraticBezierTo(-.12, -.14, 0, -1.2);
      c.drawPath(p, color(col));
      c.restore();
    }

    sparkle(22, 101, 10 + bounce, 0xffffb38d);
    sparkle(249, 45, 13 - bounce * 2, 0xffee869c);
    sparkle(268, 68, 6 + bounce, 0xffffbb7a);
    c.drawOval(
      const Rect.fromLTWH(25, 221, 254, 21),
      color(0x25a95641)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    const cream = [0xfffffff8, 0xfffff8e9, 0xfff9dfbf, 0xffdbac90];
    const pad = [0xfffdf5ec, 0xffc7b9b2, 0xff83736e];
    const ear = [0xffe6d9cd, 0xffad9e96, 0xff6e615e];
    c.save();
    c.translate(0, bounce * 1.3 - glance * 2);
    final band = Path()
      ..moveTo(54, 128)
      ..cubicTo(45, -18, 230, -20, 226, 121);
    line(band, 19, 0xff817372);
    line(band.shift(const Offset(0, -4)), 14, 0xffb7a89d);
    line(band.shift(const Offset(0, -8)), 3.2, 0xffe9ded1);
    oval(221, 122, 42, 72, ear, angle: -.15);
    final bean = Path()
      ..moveTo(47, 166)
      ..cubicTo(50, 138, 55, 128, 60, 106)
      ..cubicTo(65, 49, 102, 31, 141, 31)
      ..cubicTo(187, 30, 219, 64, 222, 107)
      ..cubicTo(225, 144, 250, 169, 231, 204)
      ..cubicTo(209, 243, 79, 238, 57, 211)
      ..quadraticBezierTo(40, 195, 47, 166);
    c.drawPath(bean, gradient(bean.getBounds(), cream));
    line(bean, 1.15, 0x55c18761);
    oval(75, 210, 56, 37, cream, angle: .4);
    oval(195, 216, 52, 32, cream);
    c.save();
    c.translate(7 - glance * 10, 8 - glance * 12);
    for (final side in [-1, 1]) {
      final x = 148 + side * 25.0;
      final r = Rect.fromCenter(
        center: Offset(x + side * 14, 123),
        width: 28,
        height: 17,
      );
      c.drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xfffc9d95), Color(0x00ff9a97)],
          ).createShader(r),
      );
      oval(x, 109, 9, 13 * blink, [0xff604038, 0xff382721, 0xff221817]);
      if (blink > .5) {
        c.drawCircle(Offset(x - 1.6, 107), 1.45, color(0xfffff9f5));
      }
    }
    line(
      Path()
        ..moveTo(141, 120)
        ..cubicTo(143, 127, 153, 127, 155, 120),
      3.7,
      0xff563626,
    );
    c.restore();
    line(
      Path()
        ..moveTo(87, 54)
        ..quadraticBezierTo(73, 64, 72, 81),
      6,
      0xfffcf8df,
    );
    oval(63, 125, 43, 73, ear, angle: .1);
    oval(53, 124, 39, 65, pad, angle: .09);
    oval(51, 123, 27, 51, [0xfff0e9df, 0xffc1b6ae, 0xff95877e], angle: .09);
    oval(225, 123, 31, 67, ear, angle: -.12);
    oval(231, 122, 25, 58, pad, angle: -.12);
    c.restore();
    final deck = Path()
      ..moveTo(92, 214)
      ..lineTo(147, 196)
      ..lineTo(273, 223)
      ..lineTo(228, 237)
      ..lineTo(99, 228)
      ..quadraticBezierTo(89, 227, 92, 214);
    c.drawPath(
      deck,
      gradient(deck.getBounds(), [0xffaaa4a4, 0xff797579], linear: true),
    );
    c.drawPath(
      Path()
        ..moveTo(92, 214)
        ..lineTo(147, 192)
        ..lineTo(271, 216)
        ..lineTo(228, 230)
        ..lineTo(92, 220)
        ..close(),
      color(0xffd5d2d3),
    );
    oval(210, 181 - tap * 3, 40, 52, cream, angle: -.4);
    oval(116, 188 + tap * 4, 64, 38, cream, angle: .56);
    final lid = Path()
      ..moveTo(140, 224)
      ..lineTo(165, 153)
      ..quadraticBezierTo(168, 145, 176, 145)
      ..lineTo(284, 146)
      ..quadraticBezierTo(293, 146, 290, 155)
      ..lineTo(269, 222)
      ..quadraticBezierTo(267, 230, 260, 230)
      ..lineTo(142, 227)
      ..close();
    c.drawPath(lid.shift(const Offset(1, 3)), color(0xff87848a));
    c.drawPath(
      lid,
      gradient(lid.getBounds(), [
        0xffece9e6,
        0xffc6c2c1,
        0xffa19ea3,
      ], linear: true),
    );
    line(lid, 1.5, 0xffbebaba);
    c.save();
    c.translate(218, 187);
    c.skew(-.25, 0);
    for (var i = 0; i < 5; i++) {
      c.rotate(math.pi * 2 / 5);
      c.drawCircle(const Offset(0, -6), 5, color(0xfffff9f0));
    }
    c.drawCircle(Offset.zero, 3.8, color(0xffefa0a6));
    c.restore();
    c.restore();
  }
}
