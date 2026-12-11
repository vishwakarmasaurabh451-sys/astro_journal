import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/line_icons.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/home_overview.dart';

class DailyHoroscopeCard extends StatefulWidget {
  const DailyHoroscopeCard({
    super.key,
    required this.horoscope,
    this.onReadMore,
  });

  final DailyHoroscope horoscope;
  final VoidCallback? onReadMore;

  @override
  State<DailyHoroscopeCard> createState() => _DailyHoroscopeCardState();
}

class _DailyHoroscopeCardState extends State<DailyHoroscopeCard>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4800),
  )..repeat(reverse: true);

  static const _spinPeriod = Duration(milliseconds: 7000);
  static const _spinTurn = Duration(milliseconds: 1600);
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: _spinPeriod,
  );
  late final Animation<double> _turn = CurvedAnimation(
    parent: _spin,
    curve: Interval(
      0,
      _spinTurn.inMilliseconds / _spinPeriod.inMilliseconds,
      curve: Curves.easeInOutCubic,
    ),
  );

  Timer? _startSpin;

  @override
  void initState() {
    super.initState();
    _startSpin = Timer(const Duration(milliseconds: 4000), _spin.repeat);
  }

  @override
  void dispose() {
    _startSpin?.cancel();
    _float.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.horoscope;
    return Pressable(
      onTap: widget.onReadMore,
      pressedScale: 0.985,
      semanticLabel: '${h.sign.label} horoscope, read more',
      child: SizedBox(
        width: 352.r,
        height: 190.r,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const DesignImage(
              AppAssets.homeHoroscopeCardBg,
              width: 352,
              height: 190,
            ),
            Positioned(
              left: 222.r,
              top: -37.r,
              child: AnimatedBuilder(
                animation: Listenable.merge([_float, _turn]),
                builder: (context, child) {
                  final bob = Curves.easeInOutSine.transform(_float.value);
                  final angle = _turn.value * 2 * math.pi;
                  final glint = math.sin(_turn.value * math.pi).abs();
                  return Transform.translate(
                    offset: Offset(0, -6.r * bob),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0015)
                        ..rotateY(angle),
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          Colors.white.withValues(alpha: 0.35 * glint),
                          BlendMode.srcATop,
                        ),
                        child: child,
                      ),
                    ),
                  );
                },
                child: const DesignImage(
                  AppAssets.homeGeminiCoin,
                  width: 115,
                  height: 100,
                ),
              ),
            ),
            Positioned(
              left: 19.r,
              top: 17.3.r,
              child: Text(h.sign.label, style: AppText.horoscopeSign),
            ),
            Positioned(
              left: 19.r,
              top: 45.4.r,
              child: Text(
                DateFormat('d MMMM yyyy').format(h.date),
                style: AppText.horoscopeDate,
              ),
            ),
            Positioned(
              left: 19.r,
              top: 76.8.r,
              width: 244.r,
              child: Text(
                h.summary,
                style: AppText.horoscopeBody,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Positioned(
              right: 22.r,
              top: 158.9.r,
              child: Row(
                children: [
                  Text('Read more', style: AppText.readMore),
                  SizedBox(width: 7.r),
                  const ChevronIcon(
                    width: 5,
                    height: 9,
                    color: AppColors.readMore,
                    stroke: 1.2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
