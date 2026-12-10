import 'package:astro_journal/features/home/data/datasources/home_local_data_source.dart';
import 'package:astro_journal/features/home/data/repositories/home_repository_impl.dart';
import 'package:astro_journal/features/home/domain/entities/age_breakdown.dart';
import 'package:astro_journal/features/home/domain/usecases/get_home_overview.dart';
import 'package:astro_journal/features/home/presentation/cubit/age_clock_cubit.dart';
import 'package:astro_journal/features/home/presentation/cubit/home_cubit.dart';
import 'package:astro_journal/features/insights/data/datasources/insights_local_data_source.dart';
import 'package:astro_journal/features/insights/data/repositories/insights_repository_impl.dart';
import 'package:astro_journal/features/insights/domain/entities/insights.dart';
import 'package:astro_journal/features/insights/domain/usecases/insights_usecases.dart';
import 'package:astro_journal/features/insights/presentation/cubit/insights_cubit.dart';
import 'package:astro_journal/features/journal/data/datasources/journal_local_data_source.dart';
import 'package:astro_journal/features/journal/data/repositories/journal_repository_impl.dart';
import 'package:astro_journal/features/journal/domain/usecases/journal_usecases.dart';
import 'package:astro_journal/features/journal/presentation/cubit/journal_cubit.dart';
import 'package:astro_journal/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

JournalCubit _journalCubit() {
  final repo = JournalRepositoryImpl(
    JournalMemoryDataSource(latency: Duration.zero),
  );
  final months = JournalCubit.monthRange(DateTime(2026, 12));
  return JournalCubit(
    getEntries: GetJournalEntries(repo),
    addEntry: AddJournalEntry(repo),
    months: months,
    initialMonth: DateTime(2026, 10),
  );
}

InsightsCubit _insightsCubit() {
  final repo = InsightsRepositoryImpl(
    const InsightsMockDataSource(latency: Duration.zero),
  );
  return InsightsCubit(
    getOverview: GetInsightsOverview(repo),
    getReport: GetInsightReport(repo),
  );
}

void main() {
  group('NavigationCubit', () {
    blocTest<NavigationCubit, AppTab>(
      'emits the selected tab and ignores re-selecting it',
      build: NavigationCubit.new,
      act: (c) => c
        ..select(AppTab.journal)
        ..select(AppTab.journal)
        ..select(AppTab.insights),
      expect: () => [AppTab.journal, AppTab.insights],
    );
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'loads the overview from the repository',
      build: () => HomeCubit(
        const GetHomeOverview(
          HomeRepositoryImpl(HomeMockDataSource(latency: Duration.zero)),
        ),
      ),
      act: (c) => c.load(),
      expect: () => [
        const HomeState(),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.ready)
            .having((s) => s.overview?.profile.firstName, 'name', 'Saniya')
            .having((s) => s.overview?.goals, 'goals', isEmpty),
      ],
    );
  });

  group('AgeClockCubit', () {
    test('emits a new breakdown every tick and stops when paused', () async {
      var now = DateTime(2026, 12, 10, 23, 40, 20);
      final cubit = AgeClockCubit(
        clock: () => now,
        tick: const Duration(milliseconds: 10),
      );
      final seen = <AgeBreakdown?>[];
      final sub = cubit.stream.listen(seen.add);

      cubit.start(DateTime(2004, 2, 20, 9, 32));
      await Future<void>.delayed(Duration.zero);
      expect(seen.single?.seconds, 20);

      now = now.add(const Duration(seconds: 1));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(seen.last?.seconds, 21);

      cubit.pause();
      final countWhilePaused = seen.length;
      now = now.add(const Duration(seconds: 5));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(seen.length, countWhilePaused);

      cubit.resume();
      await Future<void>.delayed(Duration.zero);
      expect(seen.last?.seconds, 26);

      await sub.cancel();
      await cubit.close();
    });
  });

  group('JournalCubit', () {
    blocTest<JournalCubit, JournalState>(
      'loads entries and shows only the selected month',
      build: _journalCubit,
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, JournalStatus.ready);
        expect(c.state.selectedMonth, DateTime(2026, 10));
        expect(c.state.visibleEntries.map((e) => e.title), [
          'A Day To Remember',
          'A Thought To Keep',
          'Something I Realized',
        ]);
      },
    );

    blocTest<JournalCubit, JournalState>(
      'switching month filters the list',
      build: _journalCubit,
      act: (c) async {
        await c.load();
        c.selectMonth(DateTime(2026, 9));
      },
      verify: (c) {
        expect(c.state.visibleEntries, hasLength(2));
        expect(
          c.state.visibleEntries.every((e) => e.createdAt.month == 9),
          isTrue,
        );
      },
    );

    blocTest<JournalCubit, JournalState>(
      'ignores months outside the selector and out-of-range indexes',
      build: _journalCubit,
      act: (c) => c
        ..selectMonth(DateTime(2020))
        ..selectMonthAt(99),
      expect: () => <JournalState>[],
    );

    blocTest<JournalCubit, JournalState>(
      'adding an entry inserts it and jumps to its month',
      build: _journalCubit,
      act: (c) async {
        await c.load();
        await c.addEntry(
          title: '  Fresh Start ',
          body: 'Body',
          at: DateTime(2026, 12, 1, 9),
        );
      },
      verify: (c) {
        expect(c.state.selectedMonth, DateTime(2026, 12));
        expect(c.state.visibleEntries.first.title, 'Fresh Start');
        expect(c.state.lastAddedId, c.state.visibleEntries.first.id);
      },
    );

    test('an empty title is rejected', () async {
      final cubit = _journalCubit();
      await cubit.load();
      final ok = await cubit.addEntry(
        title: '   ',
        body: '',
        at: DateTime(2026, 12),
      );
      expect(ok, isFalse);
      await cubit.close();
    });
  });

  group('InsightsCubit', () {
    blocTest<InsightsCubit, InsightsState>(
      'loads profile, destiny number and today’s report',
      build: _insightsCubit,
      act: (c) => c.load(),
      verify: (c) {
        final s = c.state;
        expect(s.isReady, isTrue);
        expect(s.period, InsightPeriod.today);
        expect(s.report?.focusArea, 'Career');
        expect(s.overview?.destiny.value, 7);
        expect(s.overview?.profile.fullName, 'Gilli Gaurav Singh');
      },
    );

    blocTest<InsightsCubit, InsightsState>(
      'changing period updates the tab immediately, then the report',
      build: _insightsCubit,
      act: (c) async {
        await c.load();
        await c.selectPeriod(InsightPeriod.tomorrow);
      },
      skip: 2,
      expect: () => [
        isA<InsightsState>()
            .having((s) => s.period, 'period', InsightPeriod.tomorrow)
            .having((s) => s.report?.period, 'report', InsightPeriod.today),
        isA<InsightsState>()
            .having((s) => s.report?.period, 'report', InsightPeriod.tomorrow)
            .having((s) => s.report?.focusArea, 'focus', 'Love'),
      ],
    );
  });
}
