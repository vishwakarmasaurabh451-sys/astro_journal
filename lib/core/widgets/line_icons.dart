import 'package:flutter/widgets.dart';

import '../responsive/design_scale.dart';

class PlusIcon extends StatelessWidget {
  const PlusIcon({
    super.key,
    required this.size,
    required this.color,
    this.stroke = 2,
  });

  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size.r),
    painter: _PlusPainter(color, stroke.r),
  );
}

class ChevronIcon extends StatelessWidget {
  const ChevronIcon({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    this.stroke = 1.6,
  });

  final double width;
  final double height;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width.r, height.r),
    painter: _ChevronPainter(color, stroke.r),
  );
}

class _PlusPainter extends CustomPainter {
  _PlusPainter(this.color, this.stroke);

  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final c = size.center(Offset.zero);
    canvas
      ..drawLine(Offset(0, c.dy), Offset(size.width, c.dy), paint)
      ..drawLine(Offset(c.dx, 0), Offset(c.dx, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _PlusPainter old) =>
      old.color != color || old.stroke != stroke;
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.color, this.stroke);

  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = stroke / 2;
    final path = Path()
      ..moveTo(inset, inset)
      ..lineTo(size.width - inset, size.height / 2)
      ..lineTo(inset, size.height - inset);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter old) =>
      old.color != color || old.stroke != stroke;
}
