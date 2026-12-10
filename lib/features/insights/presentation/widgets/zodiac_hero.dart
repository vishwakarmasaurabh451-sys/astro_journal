import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/ornaments.dart';
import '../../domain/entities/insights.dart';

class ZodiacHero extends StatefulWidget {
  const ZodiacHero({super.key, required this.profile});

  final AstroProfile profile;

  @override
  State<ZodiacHero> createState() => _ZodiacHeroState();
}

class _ZodiacHeroState extends State<ZodiacHero> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 2),
  )..repeat();

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _spin.dispose();
    _intro.dispose();
    super.dispose();
  }

  Animation<double> _interval(
    double begin,
    double end, [
    Curve curve = Curves.easeOutBack,
  ]) => CurvedAnimation(
    parent: _intro,
    curve: Interval(begin, end, curve: curve),
  );

  Widget _place(double x, double y, Widget child) =>
      Positioned(left: x.r, top: y.r, child: child);

  Widget _pop(Animation<double> a, Widget child) => AnimatedBuilder(
    animation: a,
    child: child,
    builder: (context, child) => Opacity(
      opacity: a.value.clamp(0.0, 1.0),
      child: Transform.scale(scale: 0.6 + 0.4 * a.value, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final bubbles = <(double, double, String, double, double)>[
      (79, 312, AppAssets.signCrab, 33, 33),
      (106, 365, AppAssets.signVirgo, 41, 40),
      (254, 365, AppAssets.signRam, 40, 40),
      (289, 312, AppAssets.signBull, 33, 33),
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 165.8.r,
          child: Column(
            children: [
              Text(p.fullName, style: AppText.profileName),
              SizedBox(height: 0.96.r),
              Text(
                'You • ${DateFormat('MMM d, yyyy').format(p.birthDate).replaceFirst('Sep ', 'Sept ')}',
                style: AppText.profileMeta,
              ),
            ],
          ),
        ),
        _place(
          40,
          155,
          const DesignImage(
            AppAssets.insightsWheelBase,
            width: 322,
            height: 322,
          ),
        ),
        _place(
          93.5,
          208,
          RotationTransition(
            turns: _spin,
            child: const DesignImage(
              AppAssets.insightsWheelStars,
              width: 214,
              height: 214,
            ),
          ),
        ),
        for (var i = 0; i < bubbles.length; i++)
          _place(
            bubbles[i].$1,
            bubbles[i].$2,
            _pop(
              _interval(0.35 + i * 0.1, 0.75 + i * 0.06),
              DesignImage(
                bubbles[i].$3,
                width: bubbles[i].$4,
                height: bubbles[i].$5,
              ),
            ),
          ),
        _place(
          140,
          244,
          _pop(
            _interval(0.0, 0.6),
            _Breathing(
              child: const DesignImage(
                AppAssets.insightsLion,
                width: 122,
                height: 134,
              ),
            ),
          ),
        ),
        _place(
          170,
          385,
          _pop(
            _interval(0.25, 0.7),
            const DesignImage(AppAssets.signLeoSelected, width: 61, height: 60),
          ),
        ),
        _place(
          29,
          227,
          const DesignImage(AppAssets.glyphCancer, width: 23, height: 20),
        ),
        _place(
          62,
          221.7,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.sunSign.label, style: AppText.signName),
              Text('Sun sign', style: AppText.signCaption),
            ],
          ),
        ),
        Positioned(
          right: 63.r,
          top: 221.7.r,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(p.moonSign.label, style: AppText.signName),
              Text('Moon sign', style: AppText.signCaption),
            ],
          ),
        ),
        _place(
          350,
          226,
          const DesignImage(AppAssets.glyphLeo, width: 22, height: 22),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 447.8.r,
          child: Text(
            p.moonSign.label,
            textAlign: TextAlign.center,
            style: AppText.selectedSign,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 495.r,
          child: const Center(child: StarDotsOrnament()),
        ),
      ],
    );
  }
}

class _Breathing extends StatefulWidget {
  const _Breathing({required this.child});

  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => Transform.scale(
      scale: 1 + 0.015 * math.sin(_c.value * 2 * math.pi),
      child: child,
    ),
  );
}
