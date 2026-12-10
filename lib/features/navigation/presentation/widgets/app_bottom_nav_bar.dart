import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/responsive/screen_insets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../cubit/navigation_cubit.dart';

class _NavItem {
  const _NavItem(
    this.tab,
    this.label,
    this.asset,
    this.iconWidth,
    this.centerX,
  );

  final AppTab tab;
  final String label;
  final String asset;
  final double iconWidth;

  final double centerX;
}

const _items = [
  _NavItem(AppTab.home, 'Home', AppAssets.navHome, 27, 64),
  _NavItem(AppTab.goals, 'Goals', AppAssets.navGoals, 29, 155),
  _NavItem(AppTab.journal, 'Journal', AppAssets.navJournal, 28, 246),
  _NavItem(AppTab.insights, 'Insights', AppAssets.navInsights, 31, 336.5),
];

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppTab selected;
  final ValueChanged<AppTab> onSelected;

  static const _indicatorWidth = 32.4;
  static const _duration = Duration(milliseconds: 360);

  @override
  Widget build(BuildContext context) {
    final current = _items.firstWhere((i) => i.tab == selected);
    return Container(
      height: context.navBarHeight,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.19),
            offset: Offset(0, -5.r),
            blurRadius: 32.7.r,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final item in _items)
            Positioned(
              left: (item.centerX - 45).r,
              width: 90.r,
              top: 0,
              height: kNavBarContentHeight.r,
              child: _Tab(
                item: item,
                selected: item.tab == selected,
                onTap: () => onSelected(item.tab),
              ),
            ),
          AnimatedPositioned(
            duration: _duration,
            curve: Curves.easeOutCubic,
            left: (current.centerX - _indicatorWidth / 2).r,
            top: 0,
            child: const _Indicator(width: _indicatorWidth),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            end: selected ? AppColors.teal : AppColors.navInactive,
          ),
          duration: AppBottomNavBar._duration,
          builder: (context, color, _) => Column(
            children: [
              SizedBox(height: 9.r),
              AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: AppBottomNavBar._duration,
                curve: Curves.easeOutBack,
                child: DesignImage(
                  item.asset,
                  width: item.iconWidth,
                  height: 28,
                  color: color,
                ),
              ),
              SizedBox(height: 4.5.r),
              Text(
                item.label,
                style: AppText.navLabel.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.r,
      height: 7.3.r,
      child: CustomPaint(painter: _IndicatorPainter()),
    );
  }
}

class _IndicatorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bar = size.height * 0.48;
    final glow = Paint()
      ..color = AppColors.teal.withValues(alpha: 0.55)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.26);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 1.6),
        width: size.width * 1.1,
        height: size.height * 2.2,
      ),
      glow,
    );
    final paint = Paint()..color = AppColors.teal;
    final r = Radius.circular(bar / 2);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        0,
        0,
        size.width,
        bar,
        bottomLeft: r,
        bottomRight: r,
      ),
      paint,
    );
    final cx = size.width / 2;
    final notch = Path()
      ..moveTo(cx - size.height * 0.55, bar - 0.5)
      ..lineTo(cx + size.height * 0.55, bar - 0.5)
      ..lineTo(cx, size.height)
      ..close();
    canvas.drawPath(notch, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
