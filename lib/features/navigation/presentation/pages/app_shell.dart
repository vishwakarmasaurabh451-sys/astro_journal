import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../goals/presentation/pages/goals_page.dart';
import '../../../home/presentation/cubit/age_clock_cubit.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../insights/presentation/pages/insights_page.dart';
import '../../../journal/presentation/pages/journal_page.dart';
import '../cubit/navigation_cubit.dart';
import '../widgets/app_bottom_nav_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _pages = <AppTab, Widget>{
    AppTab.home: HomePage(),
    AppTab.goals: GoalsPage(),
    AppTab.journal: JournalPage(),
    AppTab.insights: InsightsPage(),
  };

  final Set<AppTab> _visited = {};

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NavigationCubit, AppTab>(
      listener: (context, tab) {
        final clock = context.read<AgeClockCubit>();
        tab == AppTab.home ? clock.resume() : clock.pause();
      },
      builder: (context, tab) {
        _visited.add(tab);
        final darkHeader = tab == AppTab.home;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              (darkHeader
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark)
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            extendBody: true,
            body: Stack(
              children: [
                for (final entry in _pages.entries)
                  if (_visited.contains(entry.key))
                    _TabPage(
                      key: ValueKey(entry.key),
                      active: entry.key == tab,
                      child: entry.value,
                    ),
              ],
            ),
            bottomNavigationBar: AppBottomNavBar(
              selected: tab,
              onSelected: context.read<NavigationCubit>().select,
            ),
          ),
        );
      },
    );
  }
}

class _TabPage extends StatelessWidget {
  const _TabPage({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  static const _duration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: _duration,
          curve: Curves.easeOut,
          child: AnimatedScale(
            scale: active ? 1 : 0.985,
            duration: _duration,
            curve: Curves.easeOut,
            child: TickerMode(enabled: active, child: child),
          ),
        ),
      ),
    );
  }
}
