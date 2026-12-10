import 'package:flutter/material.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/insights.dart';

class PeriodTabs extends StatefulWidget {
  const PeriodTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final InsightPeriod selected;
  final ValueChanged<InsightPeriod> onSelected;

  @override
  State<PeriodTabs> createState() => _PeriodTabsState();
}

class _PeriodTabsState extends State<PeriodTabs> {
  late final ScrollController _controller = ScrollController(
    initialScrollOffset: 71.9.r,
  );
  final _keys = {for (final p in InsightPeriod.values) p: GlobalKey()};

  @override
  void didUpdateWidget(covariant PeriodTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      final ctx = _keys[widget.selected]!.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.16,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final periods = InsightPeriod.values;
    return SizedBox(
      height: 22.r,
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 26.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < periods.length; i++) ...[
              if (i > 0) const _Separator(),
              _Tab(
                key: _keys[periods[i]],
                period: periods[i],
                selected: periods[i] == widget.selected,
                onTap: () => widget.onSelected(periods[i]),
              ),
            ],
            const _Separator(),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.period,
    required this.selected,
    required this.onTap,
  });

  final InsightPeriod period;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: period.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 2.r),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: selected
                  ? AppText.periodSelected
                  : AppText.periodUnselected,
              child: Text(period.label.toUpperCase()),
            ),
            SizedBox(height: 1.r),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              child: SizedBox(
                width: 46.r,
                height: 3.r,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(height: 1.r, color: AppColors.primary),
                    ),
                    SizedBox(width: 2.r),
                    Container(
                      width: 3.r,
                      height: 3.r,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 2.r),
                    Expanded(
                      child: Container(height: 1.r, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    Widget dot(double size) => Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(left: 12.r, right: 12.r, top: 7.5.r),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dot(1),
          SizedBox(width: 2.r),
          dot(3),
          SizedBox(width: 2.r),
          dot(1),
        ],
      ),
    );
  }
}
