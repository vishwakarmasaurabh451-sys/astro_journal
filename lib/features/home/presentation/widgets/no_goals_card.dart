import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/line_icons.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../core/widgets/shimmer_sweep.dart';

class NoGoalsCard extends StatelessWidget {
  const NoGoalsCard({super.key, this.onCreateGoal});

  final VoidCallback? onCreateGoal;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 351.r,
      height: 176.r,
      child: Stack(
        children: [
          const DesignImage(AppAssets.homeGoalsCardBg, width: 351, height: 176),
          Positioned(
            left: 21.r,
            top: 20.r,
            child: Text('No Goals Yet', style: AppText.cardTitle),
          ),
          Positioned(
            left: 21.r,
            top: 51.r,
            width: 168.r,
            child: Text(
              'Let your intentions guide your journey.',
              style: AppText.cardSubtitle,
            ),
          ),
          Positioned(
            left: 37.r,
            top: 126.r,
            child: Pressable(
              onTap: onCreateGoal,
              semanticLabel: 'Create your goal',
              child: ShimmerSweep(
                borderRadius: BorderRadius.circular(17.5.r),
                child: Container(
                  width: 271.r,
                  height: 35.r,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17.5.r),
                    border: Border.all(color: AppColors.white, width: 1.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const PlusIcon(
                        size: 11.5,
                        color: AppColors.white,
                        stroke: 1.5,
                      ),
                      SizedBox(width: 8.r),
                      Text('Create Your Goal', style: AppText.outlineButton),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
