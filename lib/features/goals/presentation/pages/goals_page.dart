import 'package:flutter/material.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/responsive/screen_insets.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../home/presentation/widgets/no_goals_card.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(
        top: context.designTop(71.7),
        bottom: context.navBarHeight + 24.r,
      ),
      children: [
        Padding(
          padding: EdgeInsets.only(left: 24.4.r),
          child: Text('Goals', style: AppText.pageTitle),
        ),
        SizedBox(height: 28.r),
        FadeSlideIn(
          child: Padding(
            padding: EdgeInsets.only(left: 26.r),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: NoGoalsCard(),
            ),
          ),
        ),
      ],
    );
  }
}
