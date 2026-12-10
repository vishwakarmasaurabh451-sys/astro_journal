import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../responsive/design_scale.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'design_image.dart';

enum NumerologyCardStyle { home, insights }

class NumerologyCard extends StatelessWidget {
  const NumerologyCard({
    super.key,
    required this.style,
    required this.guidance,
    this.luckyNumber,
  });

  final NumerologyCardStyle style;
  final String guidance;
  final int? luckyNumber;

  @override
  Widget build(BuildContext context) {
    final isHome = style == NumerologyCardStyle.home;
    final width = isHome ? 349.0 : 351.0;
    return SizedBox(
      width: width.r,
      height: 330.r,
      child: Stack(
        children: [
          DesignImage(
            isHome
                ? AppAssets.homeNumerologyCardBg
                : AppAssets.insightsNumerologyCardBg,
            width: width,
            height: 330,
          ),
          Positioned(
            left: 0,
            right: 0,
            top: (isHome ? 17.3 : 14.1).r,
            child: Text(
              'Lucky Number',
              textAlign: TextAlign.center,
              style: AppText.luckyNumberLabel(large: !isHome),
            ),
          ),
          if (!isHome && luckyNumber != null)
            Positioned(
              left: 176.5.r - 30.r,
              top: 93.5.r - 30.r,
              width: 60.r,
              height: 60.r,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: Tween(begin: 0.6, end: 1.0).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Text(
                    '$luckyNumber',
                    key: ValueKey(luckyNumber),
                    style: AppText.luckyNumberValue,
                  ),
                ),
              ),
            ),
          Positioned(
            left: (isHome ? 21 : 16).r,
            top: (isHome ? 226.2 : 227.2).r,
            child: Text('Today’s guidance:', style: AppText.guidanceTitle),
          ),
          Positioned(
            left: (isHome ? 21 : 16).r,
            top: (isHome ? 251.9 : 252.9).r,
            width: (isHome ? 290 : 322).r,
            child: Text(
              guidance,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: isHome
                  ? AppText.guidanceBody(
                      const Color(0xFF000000),
                      weight: FontWeight.w500,
                    )
                  : AppText.guidanceBody(
                      AppColors.grey07,
                      weight: FontWeight.w500,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
