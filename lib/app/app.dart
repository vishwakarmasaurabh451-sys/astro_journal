import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_assets.dart';
import '../core/responsive/design_scale.dart';
import '../core/theme/app_theme.dart';
import '../features/home/presentation/cubit/age_clock_cubit.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/insights/presentation/cubit/insights_cubit.dart';
import '../features/journal/presentation/cubit/journal_cubit.dart';
import '../features/navigation/presentation/cubit/navigation_cubit.dart';
import '../features/navigation/presentation/pages/app_shell.dart';
import 'dependencies.dart';

class AstroJournalApp extends StatelessWidget {
  const AstroJournalApp({super.key, required this.dependencies, this.clock});

  final AppDependencies dependencies;

  final DateTime Function()? clock;

  static final journalInitialMonth = DateTime(2026, 10);

  @override
  Widget build(BuildContext context) {
    final d = dependencies;
    final now = (clock ?? DateTime.now)();
    final lastMonth = DateTime(now.year, now.month);
    final months = JournalCubit.monthRange(
      lastMonth.isAfter(journalInitialMonth) ? lastMonth : DateTime(2026, 12),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(create: (_) => HomeCubit(d.getHomeOverview)..load()),
        BlocProvider(create: (_) => AgeClockCubit(clock: clock)),
        BlocProvider(
          create: (_) => JournalCubit(
            getEntries: d.getJournalEntries,
            addEntry: d.addJournalEntry,
            months: months,
            initialMonth: months.contains(journalInitialMonth)
                ? journalInitialMonth
                : months.last,
          )..load(),
        ),
        BlocProvider(
          create: (_) => InsightsCubit(
            getOverview: d.getInsightsOverview,
            getReport: d.getInsightReport,
          )..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Astro Journal',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(maxScaleFactor: 1.15),
            ),
            child: DesignScaleScope(child: child!),
          );
        },
        home: const _AssetWarmUp(child: AppShell()),
      ),
    );
  }
}

class _AssetWarmUp extends StatefulWidget {
  const _AssetWarmUp({required this.child});

  final Widget child;

  @override
  State<_AssetWarmUp> createState() => _AssetWarmUpState();
}

class _AssetWarmUpState extends State<_AssetWarmUp> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    for (final asset in AppAssets.all) {
      precacheImage(AssetImage(asset), context);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
