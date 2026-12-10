import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/age_breakdown.dart';

class _Ring {
  const _Ring({
    required this.label,
    required this.labelX,
    required this.outerRadius,
    required this.numberRadius,
    required this.stepDegrees,
    required this.activeSize,
    required this.inactiveSize,
    required this.color,
    required this.inactiveOpacity,
    required this.modulo,
    required this.value,
    this.oneBased = false,
  });

  final String label;

  final double labelX;
  final double outerRadius;
  final double numberRadius;
  final double stepDegrees;
  final double activeSize;
  final double inactiveSize;
  final Color color;
  final double inactiveOpacity;

  final int? modulo;
  final int Function(AgeBreakdown) value;

  final bool oneBased;
}

const _activeAngleDeg = -131.5;
const _labelY = 23.1;
const _visibleSteps = 7;

final _rings = <_Ring>[
  _Ring(
    label: 'Yrs',
    labelX: -269.2,
    outerRadius: 297,
    numberRadius: 273,
    stepDegrees: 14,
    activeSize: 29,
    inactiveSize: 22,
    color: AppColors.ringYears,
    inactiveOpacity: 0.14,
    modulo: null,
    value: (a) => a.years,
  ),
  _Ring(
    label: 'Mm',
    labelX: -219.6,
    outerRadius: 246,
    numberRadius: 222,
    stepDegrees: 14,
    activeSize: 26,
    inactiveSize: 19,
    color: AppColors.ringMonths,
    inactiveOpacity: 0.28,
    modulo: 12,
    value: (a) => a.months,
    oneBased: true,
  ),
  _Ring(
    label: 'Days',
    labelX: -173.6,
    outerRadius: 198,
    numberRadius: 175,
    stepDegrees: 14.5,
    activeSize: 24,
    inactiveSize: 17,
    color: AppColors.ringDays,
    inactiveOpacity: 0.28,
    modulo: 31,
    value: (a) => a.days,
  ),
  _Ring(
    label: 'Hrs',
    labelX: -128.7,
    outerRadius: 154,
    numberRadius: 130,
    stepDegrees: 15.5,
    activeSize: 17,
    inactiveSize: 13,
    color: AppColors.ringHours,
    inactiveOpacity: 0.28,
    modulo: 24,
    value: (a) => a.hours,
  ),
  _Ring(
    label: 'Mins',
    labelX: -81.1,
    outerRadius: 109,
    numberRadius: 85,
    stepDegrees: 16,
    activeSize: 16,
    inactiveSize: 11,
    color: AppColors.ringMinutes,
    inactiveOpacity: 0.26,
    modulo: 60,
    value: (a) => a.minutes,
  ),
  _Ring(
    label: 'Sec',
    labelX: -36.4,
    outerRadius: 62,
    numberRadius: 49,
    stepDegrees: 19,
    activeSize: 12.5,
    inactiveSize: 8.5,
    color: AppColors.ringSeconds,
    inactiveOpacity: 0.28,
    modulo: 60,
    value: (a) => a.seconds,
  ),
];

class AgeDial extends StatefulWidget {
  const AgeDial({super.key, required this.age});

  final AgeBreakdown? age;

  @override
  State<AgeDial> createState() => _AgeDialState();
}

class _AgeDialState extends State<AgeDial> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final AnimationController _tick = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );
  late final Animation<double> _introCurve = CurvedAnimation(
    parent: _intro,
    curve: Curves.easeOutQuart,
  );
  late final Animation<double> _tickCurve = CurvedAnimation(
    parent: _tick,
    curve: Curves.easeOutCubic,
  );

  List<bool> _advanced = List.filled(_rings.length, false);

  @override
  void initState() {
    super.initState();
    if (widget.age != null) _intro.forward();
  }

  @override
  void didUpdateWidget(covariant AgeDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.age;
    final current = widget.age;
    if (current == null || previous == current) return;
    if (previous == null) {
      _intro.forward(from: 0);
      return;
    }
    _advanced = [
      for (final ring in _rings)
        _isNext(ring.value(previous), ring.value(current)),
    ];
    if (_advanced.contains(true)) _tick.forward(from: 0);
  }

  static bool _isNext(int from, int to) =>
      to == from + 1 || (to == 0 && from > 0);

  @override
  void dispose() {
    _intro.dispose();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final age = widget.age;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _AgeDialPainter(
          age: age,
          intro: _introCurve,
          tick: _tickCurve,
          advanced: _advanced,
          scale: DesignScale.factor,
        ),
      ),
    );
  }
}

class _AgeDialPainter extends CustomPainter {
  _AgeDialPainter({
    required this.age,
    required this.intro,
    required this.tick,
    required this.advanced,
    required this.scale,
  }) : super(repaint: Listenable.merge([intro, tick]));

  final AgeBreakdown? age;
  final Animation<double> intro;
  final Animation<double> tick;
  final List<bool> advanced;
  final double scale;

  static final Map<String, TextPainter> _cache = {};

  @override
  void paint(Canvas canvas, Size size) {
    final introT = age == null ? 0.0 : intro.value;
    _paintRings(canvas, introT);
    if (age == null) return;
    for (var i = 0; i < _rings.length; i++) {
      _paintNumbers(canvas, _rings[i], age!, i, introT);
    }
    _paintLabels(canvas);
  }

  void _paintRings(Canvas canvas, double introT) {
    final shadow = Paint()
      ..color = const Color(0xFF000000).withValues(alpha: 0.10)
      ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, 6 * scale);
    for (final ring in _rings) {
      final radius = ring.outerRadius * scale;
      if (ring != _rings.first) {
        canvas.drawCircle(Offset.zero, radius + 1.5 * scale, shadow);
      }
      canvas.drawCircle(Offset.zero, radius, Paint()..color = ring.color);
    }
  }

  void _paintNumbers(
    Canvas canvas,
    _Ring ring,
    AgeBreakdown age,
    int index,
    double introT,
  ) {
    final value = ring.value(age);
    final step = ring.stepDegrees * math.pi / 180;
    final active = _activeAngleDeg * math.pi / 180;
    final tickShift = advanced[index] ? 1 - tick.value : 0.0;
    final introShift = (1 - introT) * (3 + index * 0.6);
    final numberRadius = ring.numberRadius * scale;
    final fade = Curves.easeIn.transform(introT.clamp(0.0, 1.0));

    for (var k = -_visibleSteps; k <= _visibleSteps; k++) {
      final slot = k + tickShift + introShift;
      final weight = (1 - slot.abs()).clamp(0.0, 1.0);
      final raw = value + k;
      final modulo = ring.modulo;
      if (modulo == null && raw < 0) continue;
      var shown = modulo == null ? raw : raw % modulo;
      if (ring.oneBased && shown == 0 && k != 0) shown = modulo!;

      final fontSize = ui.lerpDouble(
        ring.inactiveSize,
        ring.activeSize,
        weight,
      )!;
      final opacity = ui.lerpDouble(ring.inactiveOpacity, 1, weight)! * fade;
      if (opacity <= 0.01) continue;

      final angle = active + slot * step;
      final painter = _textPainter('$shown', fontSize, weight, opacity);
      canvas
        ..save()
        ..translate(
          math.cos(angle) * numberRadius,
          math.sin(angle) * numberRadius,
        )
        ..rotate(angle + math.pi / 2);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }

  void _paintLabels(Canvas canvas) {
    for (final ring in _rings) {
      final painter = _labelPainter(ring.label);
      painter.paint(
        canvas,
        Offset(
          ring.labelX * scale - painter.width / 2,
          _labelY * scale - painter.height / 2,
        ),
      );
    }
  }

  TextPainter _textPainter(
    String text,
    double size,
    double weight,
    double opacity,
  ) {
    final s = (size * 2).round() / 2;
    final w = (weight * 10).round() / 10;
    final o = (opacity * 25).round() / 25;
    final key = '$text|$s|$w|$o|$scale';
    final cached = _cache[key];
    if (cached != null) return cached;
    if (_cache.length > 600) _cache.clear();
    final base = AppText.dialNumber(s, active: false);
    final style = base.copyWith(
      color: AppColors.dialInk.withValues(alpha: o),
      fontVariations: [FontVariation.weight(ui.lerpDouble(500, 600, w)!)],
    );
    return _cache[key] = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  TextPainter _labelPainter(String text) {
    final key = 'label|$text|$scale';
    return _cache[key] ??= TextPainter(
      text: TextSpan(text: text, style: AppText.dialLabel),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(covariant _AgeDialPainter old) =>
      old.age != age || old.scale != scale || old.advanced != advanced;
}
