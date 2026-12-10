import 'package:astro_journal/app/app.dart';
import 'package:astro_journal/app/dependencies.dart';
import 'package:astro_journal/core/constants/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';

final _frameTime = DateTime(2026, 12, 10, 23, 40, 20);

Future<void> _boot(WidgetTester tester, {required double height}) async {
  debugDisableShadows = false;
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = Size(402 * 2, height * 2)
    ..padding = const FakeViewPadding(top: 54 * 2, bottom: 34 * 2);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    AstroJournalApp(dependencies: AppDependencies(), clock: () => _frameTime),
  );
  await tester.runAsync(() async {
    final context = tester.element(find.byType(MaterialApp));
    for (final asset in AppAssets.all) {
      await precacheImage(AssetImage(asset), context);
    }
  });
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find
        .descendant(
          of: find.byType(BottomAppBar).evaluate().isEmpty
              ? find.byType(Scaffold)
              : find.byType(BottomAppBar),
          matching: find.bySemanticsLabel(label),
        )
        .last,
  );
  await _settle(tester);
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  debugDisableShadows = true;
}

void main() {
  setUpAll(loadAppFonts);

  for (final (name, height) in [('viewport', 874.0), ('full', 2100.0)]) {
    testWidgets('home ($name)', (tester) async {
      await _boot(tester, height: height);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_$name.png'),
      );
      await _finish(tester);
    });

    testWidgets('journal ($name)', (tester) async {
      await _boot(tester, height: height);
      await _openTab(tester, 'Journal');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/journal_$name.png'),
      );
      await _finish(tester);
    });

    testWidgets('insights ($name)', (tester) async {
      await _boot(tester, height: height);
      await _openTab(tester, 'Insights');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/insights_$name.png'),
      );
      await _finish(tester);
    });
  }
}
