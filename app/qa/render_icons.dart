import 'dart:io';
import 'dart:ui';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mallow/mascot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('render native icons from Mallow vector layers', () async {
    Future<void> render(String path, int size) async {
      final r = PictureRecorder();
      final c = Canvas(r);
      c.scale(size / 300);
      c.drawColor(const Color(0xffffdfe2), BlendMode.src);
      c.translate(0, 22);
      BuddyPaint(
        const AlwaysStoppedAnimation(.55),
      ).paint(c, const Size(300, 258));
      final pic = r.endRecording();
      final bitmap = await pic.toImage(size, size);
      final raw = await bitmap.toByteData(format: ImageByteFormat.png);
      await File(path).writeAsBytes(raw!.buffer.asUint8List());
      bitmap.dispose();
      pic.dispose();
    }

    await render('web/favicon.png', 64);
    for (final n in [192, 512]) {
      for (final type in ['', 'maskable-']) {
        await render('web/icons/Icon-$type$n.png', n);
      }
    }
    for (final entry in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      await render(
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        entry.value,
      );
    }
    for (final f in Directory(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset',
    ).listSync()) {
      final matched = RegExp(
        r'Icon-App-([0-9.]+)x[0-9.]+@([123])x.png',
      ).firstMatch(f.path);
      if (matched != null) {
        await render(
          f.path,
          (double.parse(matched.group(1)!) * int.parse(matched.group(2)!))
              .round(),
        );
      }
    }
  });
}
