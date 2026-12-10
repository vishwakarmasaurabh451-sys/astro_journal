import 'package:flutter/widgets.dart';

import '../constants/app_assets.dart';
import '../responsive/design_scale.dart';
import '../theme/app_colors.dart';
import 'design_image.dart';

class DividerOrnament extends StatelessWidget {
  const DividerOrnament({super.key});

  @override
  Widget build(BuildContext context) =>
      const DesignImage(AppAssets.dividerOrnament, width: 208, height: 21);
}

class StarDotsOrnament extends StatelessWidget {
  const StarDotsOrnament({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(double size, double opacity) => Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.tealDeep.withValues(alpha: opacity),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dot(2, 0.5),
        SizedBox(width: 5.r),
        dot(4, 1),
        SizedBox(width: 3.r),
        const DesignImage(AppAssets.starOrnament, width: 19, height: 19),
        SizedBox(width: 3.r),
        dot(4, 1),
        SizedBox(width: 5.r),
        dot(2, 0.5),
      ],
    );
  }
}

class DottedLabel extends StatelessWidget {
  const DottedLabel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget dots() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(size: 1.67),
        SizedBox(width: 3.33.r),
        _Dot(size: 5),
        SizedBox(width: 3.33.r),
        _Dot(size: 1.67),
      ],
    );
    Widget line({required bool leading}) => Container(
      width: 24.5.r,
      height: 1.r,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: leading
              ? const [Color(0xFFFFFFFF), AppColors.tealDeep]
              : const [AppColors.tealDeep, Color(0xFFFFFFFF)],
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        line(leading: true),
        SizedBox(width: 3.r),
        dots(),
        SizedBox(width: 8.r),
        child,
        SizedBox(width: 8.r),
        dots(),
        SizedBox(width: 3.r),
        line(leading: false),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size.r,
    height: size.r,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.tealDeep,
    ),
  );
}
