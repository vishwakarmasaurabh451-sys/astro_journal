import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/responsive/screen_insets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/age_breakdown.dart';
import '../../domain/entities/home_overview.dart';
import 'age_dial.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.profile,
    required this.age,
    required this.greeting,
    this.onProfileTap,
    this.onNotificationsTap,
  });

  static const double sheetTop = 406;

  final UserProfile? profile;
  final AgeBreakdown? age;
  final String greeting;
  final VoidCallback? onProfileTap;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final shift = context.statusBarShift;
    final p = profile;
    return SizedBox(
      height: sheetTop.r + shift,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 40.r + shift,
            child: const DesignImage(
              AppAssets.homeHeaderPattern,
              width: 402,
              height: 300,
            ),
          ),
          Positioned(
            left: 377.2.r,
            top: 368.2.r + shift,
            child: AgeDial(age: age),
          ),
          if (p != null) ...[
            Positioned(
              left: 26.r,
              top: 71.5.r + shift,
              child: Text(greeting, style: AppText.greeting),
            ),
            Positioned(
              left: 26.r,
              top: 88.6.r + shift,
              child: Text(p.firstName, style: AppText.userName),
            ),
            Positioned(
              left: 26.r,
              top: 120.6.r + shift,
              child: _Traits(values: [p.element, p.modality, p.rulingPlanet]),
            ),
          ],
          Positioned(
            left: 270.r,
            top: 71.r + shift,
            child: _CircleIconButton(
              asset: AppAssets.icProfile,
              label: 'Profile',
              onTap: onProfileTap,
            ),
          ),
          Positioned(
            left: 330.r,
            top: 71.r + shift,
            child: _CircleIconButton(
              asset: AppAssets.icNotification,
              label: 'Notifications',
              onTap: onNotificationsTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _Traits extends StatelessWidget {
  const _Traits({required this.values});

  final List<String> values;

  @override
  Widget build(BuildContext context) {
    final dot = Padding(
      padding: EdgeInsets.only(left: 6.r, right: 7.5.r),
      child: Container(
        width: 3.r,
        height: 3.r,
        decoration: const BoxDecoration(
          color: AppColors.cyanAccent,
          shape: BoxShape.circle,
        ),
      ),
    );
    return Semantics(
      label: values.join(', '),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) dot,
            Text(values[i], style: AppText.traits),
          ],
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.asset,
    required this.label,
    this.onTap,
  });

  final String asset;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.92,
      semanticLabel: label,
      child: Container(
        width: 48.r,
        height: 48.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.headerButtonBorder, width: 1.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              offset: Offset(0, -1.r),
              blurRadius: 19.8.r,
            ),
          ],
        ),
        child: DesignImage(asset, width: 24, height: 24),
      ),
    );
  }
}
