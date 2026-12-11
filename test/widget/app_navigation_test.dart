import 'package:astro_journal/app/app.dart';
import 'package:astro_journal/app/dependencies.dart';
import 'package:astro_journal/features/insights/presentation/widgets/insight_cards.dart';
import 'package:astro_journal/features/journal/presentation/pages/journal_entry_detail_page.dart';
import 'package:astro_journal/features/journal/presentation/pages/journal_page.dart';
import 'package:astro_journal/features/journal/presentation/widgets/journal_entry_card.dart';
import 'package:astro_journal/core/widgets/openable_journal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';

Future<void> _pumpFor(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _boot(
  WidgetTester tester, {
  Size size = const Size(402, 874),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AstroJournalApp(
      dependencies: AppDependencies(),
      clock: () => DateTime(2026, 12, 10, 23, 40, 20),
    ),
  );
  await _pumpFor(tester);
}

Finder _navTab(String label) => find.bySemanticsLabel(label).last;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('boots on Home with the user’s data', (tester) async {
    await _boot(tester);
    expect(find.text('Saniya'), findsOneWidget);
    expect(find.text('No Goals Yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bottom navigation switches between the three screens', (
    tester,
  ) async {
    await _boot(tester);

    await tester.tap(_navTab('Journal'));
    await _pumpFor(tester);
    expect(find.text('Recent Entries'), findsOneWidget);
    expect(find.text('A Day To Remember'), findsOneWidget);

    await tester.tap(_navTab('Insights'));
    await _pumpFor(tester);
    expect(find.text('Gilli Gaurav Singh'), findsOneWidget);

    await tester.tap(_navTab('Home'));
    await _pumpFor(tester);
    expect(find.text('Saniya'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tapping the journal cover on Home opens the Journal tab', (
    tester,
  ) async {
    await _boot(tester);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -1400),
    );
    await _pumpFor(tester);
    await tester.tap(find.byType(OpenableJournal));
    await _pumpFor(tester);
    expect(find.text('A Space To Be You'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('choosing another month filters the journal entries', (
    tester,
  ) async {
    await _boot(tester);
    await tester.tap(_navTab('Journal'));
    await _pumpFor(tester);

    await tester.tap(find.text('Sep'));
    await _pumpFor(tester);
    expect(find.text('New Beginnings'), findsOneWidget);
    expect(find.text('A Day To Remember'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the journal book opens to today’s page and closes again', (
    tester,
  ) async {
    await _boot(tester);
    await tester.tap(_navTab('Journal'));
    await _pumpFor(tester);
    expect(find.text('Today’s Page'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(JournalPage),
        matching: find.byType(OpenableJournal),
      ),
    );
    await _pumpFor(tester);
    expect(find.text('Today’s Page'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Write an entry'));
    await _pumpFor(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tapAt(const Offset(200, 40));
    await _pumpFor(tester);

    await tester.tap(find.text('Today’s Page'));
    await _pumpFor(tester);
    expect(find.text('Today’s Page'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tapping an entry flies it into the detail page and back', (
    tester,
  ) async {
    await _boot(tester);
    await tester.tap(_navTab('Journal'));
    await _pumpFor(tester);

    await tester.tap(
      find.widgetWithText(JournalEntryCard, 'A Day To Remember'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(Hero), findsWidgets);
    await _pumpFor(tester);
    expect(find.byType(JournalEntryDetailPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(JournalEntryDetailPage),
        matching: find.text('Journal'),
      ),
    );
    await _pumpFor(tester);
    expect(find.byType(JournalEntryDetailPage), findsNothing);
    expect(find.text('Recent Entries'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Destiny number counts up once scrolled into view', (
    tester,
  ) async {
    await _boot(tester);
    await tester.tap(_navTab('Insights'));
    await _pumpFor(tester);
    final destiny = find.byType(DestinySection);
    final number = tester.widget<DestinySection>(destiny).number;

    expect(
      find.descendant(of: destiny, matching: find.text('$number')),
      findsNothing,
    );
    await tester.ensureVisible(destiny);
    await _pumpFor(tester);
    expect(
      find.descendant(of: destiny, matching: find.text('$number')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Insights period tabs swap the reading', (tester) async {
    await _boot(tester);
    await tester.tap(_navTab('Insights'));
    await _pumpFor(tester);
    expect(find.widgetWithText(SwapText, 'Career'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tomorrow'));
    await _pumpFor(tester);
    expect(find.text('Your tomorrow’s horoscope'), findsOneWidget);
    expect(find.widgetWithText(SwapText, 'Love'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in const [Size(360, 740), Size(430, 932), Size(768, 1024)]) {
    testWidgets(
      'renders without overflow at ${size.width.toInt()}×${size.height.toInt()}',
      (tester) async {
        await _boot(tester, size: size);
        for (final tab in ['Journal', 'Insights', 'Goals', 'Home']) {
          await tester.tap(_navTab(tab));
          await _pumpFor(tester, 6);
          expect(tester.takeException(), isNull, reason: '$tab at $size');
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
