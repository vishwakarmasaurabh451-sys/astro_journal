import 'dart:io';
import 'dart:ui' as ui;

import 'package:astro_journal/app/app.dart';
import 'package:astro_journal/app/dependencies.dart';
import 'package:astro_journal/core/constants/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/helpers/app_fonts.dart';

const _framesDir = String.fromEnvironment(
  'FRAMES_DIR',
  defaultValue: 'build/demo_frames',
);
const _fps = 15;
const _frame = Duration(milliseconds: 1000 ~/ _fps);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('record demo', (tester) async {
    debugDisableShadows = false;
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(402 * 2, 874 * 2)
      ..padding = const FakeViewPadding(top: 54 * 2, bottom: 34 * 2);

    final dir = Directory(_framesDir)..createSync(recursive: true);
    for (final f in dir.listSync()) {
      f.deleteSync();
    }
    final boundary = GlobalKey();
    var index = 0;
    var now = DateTime(2026, 12, 10, 23, 40, 20);
    var elapsed = Duration.zero;

    Future<void> capture() async {
      await tester.runAsync(() async {
        final ro =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '${dir.path}/f_${(index++).toString().padLeft(4, '0')}.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> play(Duration d) async {
      final frames = d.inMilliseconds ~/ _frame.inMilliseconds;
      for (var i = 0; i < frames; i++) {
        await tester.pump(_frame);
        elapsed += _frame;
        await capture();
      }
    }

    Future<void> tapLabel(String label) async {
      await tester.tap(find.bySemanticsLabel(label).last);
    }

    Future<void> scroll(double dy, {int steps = 12}) async {
      final gesture = await tester.startGesture(const Offset(200, 600));
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(Offset(0, dy / steps));
        await tester.pump(_frame);
        await capture();
      }
      await gesture.up();
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: AstroJournalApp(
          dependencies: AppDependencies(),
          clock: () => now.add(elapsed),
        ),
      ),
    );
    await tester.runAsync(() async {
      final context = tester.element(find.byType(MaterialApp));
      for (final asset in AppAssets.all) {
        await precacheImage(AssetImage(asset), context);
      }
    });

    await play(const Duration(milliseconds: 3600));
    await scroll(-520);
    await play(const Duration(milliseconds: 900));
    await scroll(520);
    await play(const Duration(milliseconds: 500));

    await tapLabel('Journal');
    await play(const Duration(milliseconds: 1800));
    await scroll(-430);
    await play(const Duration(milliseconds: 600));
    await tester.tap(find.text('Sep'));
    await play(const Duration(milliseconds: 1500));
    await tester.tap(find.text('Oct'));
    await play(const Duration(milliseconds: 1300));

    await tapLabel('Insights');
    await play(const Duration(milliseconds: 2000));
    await tapLabel('Tomorrow');
    await play(const Duration(milliseconds: 1400));
    await scroll(-460);
    await play(const Duration(milliseconds: 900));
    await scroll(-700, steps: 16);
    await play(const Duration(milliseconds: 1000));

    await tapLabel('Home');
    await play(const Duration(milliseconds: 1500));

    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
    tester.view.reset();
  });
}
