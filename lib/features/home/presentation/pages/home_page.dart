import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/responsive/screen_insets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/journal_cover.dart';
import '../../../../core/widgets/numerology_card.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../navigation/presentation/cubit/navigation_cubit.dart';
import '../../domain/entities/age_breakdown.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/age_clock_cubit.dart';
import '../cubit/home_cubit.dart';
import '../widgets/daily_horoscope_card.dart';
import '../widgets/home_header.dart';
import '../widgets/no_goals_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static String greetingFor(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) return 'Good Morning,';
    if (hour >= 12 && hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (a, b) => a.overview != b.overview && b.overview != null,
      listener: (context, state) => context.read<AgeClockCubit>().start(
        state.overview!.profile.birthDateTime,
      ),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final overview = state.overview;
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 446.r + context.statusBarShift,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.headerTop, AppColors.headerBottom],
                    ),
                  ),
                ),
              ),
              CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        BlocBuilder<AgeClockCubit, AgeBreakdown?>(
                          builder: (context, age) => HomeHeader(
                            profile: overview?.profile,
                            age: age,
                            greeting: greetingFor(DateTime.now()),
                          ),
                        ),
                        _Sheet(state: state),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final overview = state.overview;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(bottom: 58.r + context.navBarHeight),
      child: switch ((state.status, overview)) {
        (_, final HomeOverview o) => _Content(overview: o),
        (HomeStatus.failure, _) => _Failure(
          onRetry: () => context.read<HomeCubit>().load(),
        ),
        _ => SizedBox(
          height: 300.r,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.teal,
              strokeWidth: 2,
            ),
          ),
        ),
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.overview});

  final HomeOverview overview;

  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavigationCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 33.8.r),
        _section(
          index: 0,
          title: 'Goal’s',
          gap: 16.56,
          child: Padding(
            padding: EdgeInsets.only(left: 26.r),
            child: NoGoalsCard(onCreateGoal: () => nav.select(AppTab.goals)),
          ),
        ),
        SizedBox(height: 36.8.r),
        _section(
          index: 1,
          title: 'Today’s Horoscope',
          gap: 16.56,
          child: Padding(
            padding: EdgeInsets.only(left: 26.r),
            child: DailyHoroscopeCard(
              horoscope: overview.horoscope,
              onReadMore: () => nav.select(AppTab.insights),
            ),
          ),
        ),
        SizedBox(height: 36.8.r),
        _section(
          index: 2,
          title: 'Today’s Numerology',
          gap: 17.56,
          child: Padding(
            padding: EdgeInsets.only(left: 26.r),
            child: NumerologyCard(
              style: NumerologyCardStyle.home,
              luckyNumber: overview.numerology.luckyNumber,
              guidance: overview.numerology.guidance,
            ),
          ),
        ),
        SizedBox(height: 46.8.r),
        _section(
          index: 3,
          title: 'Your Journal',
          gap: 6.56,
          child: Padding(
            padding: EdgeInsets.only(left: 8.r),
            child: Pressable(
              onTap: () => nav.select(AppTab.journal),
              pressedScale: 0.98,
              semanticLabel: 'Open your journal',
              child: const JournalCover(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _section({
    required int index,
    required String title,
    required double gap,
    required Widget child,
  }) {
    return FadeSlideIn(
      index: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 26.r),
            child: SectionTitle(title),
          ),
          SizedBox(height: gap.r),
          child,
        ],
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300.r,
      child: Center(
        child: TextButton(
          onPressed: onRetry,
          child: const Text('Couldn’t load. Tap to retry'),
        ),
      ),
    );
  }
}
