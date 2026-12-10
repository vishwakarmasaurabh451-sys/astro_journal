import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/responsive/screen_insets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/numerology_card.dart';
import '../../../../core/widgets/section_title.dart';
import '../../domain/entities/insights.dart';
import '../cubit/insights_cubit.dart';
import '../widgets/insight_cards.dart';
import '../widgets/period_tabs.dart';
import '../widgets/zodiac_hero.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  static String horoscopeTitle(InsightPeriod period) => switch (period) {
    InsightPeriod.week => 'Your weekly horoscope',
    InsightPeriod.month => 'Your monthly horoscope',
    _ => 'Your ${period.label.toLowerCase()}’s horoscope',
  };

  @override
  Widget build(BuildContext context) {
    final shift = context.statusBarShift;
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: shift,
          child: const DesignImage(
            AppAssets.insightsHeaderBg,
            width: 402,
            height: 540,
          ),
        ),
        CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: BlocBuilder<InsightsCubit, InsightsState>(
                builder: (context, state) => _Body(state: state),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final InsightsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InsightsCubit>();
    final header = SizedBox(
      height: context.designTop(532.8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 24.4.r,
            top: context.designTop(71.7),
            child: Semantics(
              header: true,
              child: Text('Insights', style: AppText.pageTitle),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: context.designTop(116),
            child: PeriodTabs(
              selected: state.period,
              onSelected: cubit.selectPeriod,
            ),
          ),
          if (state.overview case final overview?)
            Positioned.fill(
              top: context.statusBarShift,
              child: ZodiacHero(profile: overview.profile),
            ),
        ],
      ),
    );

    final report = state.report;
    final overview = state.overview;
    if (report == null || overview == null) {
      return Column(
        children: [
          header,
          SizedBox(
            height: 240.r,
            child: Center(
              child: state.status == InsightsStatus.failure
                  ? TextButton(
                      onPressed: cubit.load,
                      child: Text(
                        'Couldn’t load insights. Retry',
                        style: AppText.addEntry,
                      ),
                    )
                  : const CircularProgressIndicator(
                      color: AppColors.teal,
                      strokeWidth: 2,
                    ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        FadeSlideIn(
          child: Padding(
            padding: EdgeInsets.only(left: 25.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Astrology'),
                SizedBox(height: 15.56.r),
                FocusOfDayCard(focus: report.focusArea),
                SizedBox(height: 15.r),
                HoroscopeTextCard(
                  title: InsightsPage.horoscopeTitle(state.period),
                  body: report.horoscope,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 25.2.r),
        FadeSlideIn(
          index: 1,
          child: LuckRow(
            direction: report.favourableDirection,
            colour: report.luckyColour,
          ),
        ),
        SizedBox(height: 8.8.r),
        FadeSlideIn(
          index: 2,
          child: Padding(
            padding: EdgeInsets.only(left: 6.r),
            child: FunFactsCard(fact: report.funFact),
          ),
        ),
        SizedBox(height: 7.8.r),
        FadeSlideIn(
          index: 3,
          child: Padding(
            padding: EdgeInsets.only(left: 26.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Numerology'),
                SizedBox(height: 13.56.r),
                NumerologyCard(
                  style: NumerologyCardStyle.insights,
                  luckyNumber: report.luckyNumber,
                  guidance: report.guidance,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 29.r),
        FadeSlideIn(
          index: 4,
          child: DestinySection(
            number: overview.destiny.value,
            archetype: overview.destiny.archetype,
          ),
        ),
        SizedBox(height: 37.r + context.navBarHeight),
      ],
    );
  }
}
