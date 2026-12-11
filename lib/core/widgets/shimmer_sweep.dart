import 'dart:async';
import 'package:flutter/widgets.dart';

class ShimmerSweep extends StatefulWidget {
  const ShimmerSweep({
    super.key,
    required this.child,
    required this.borderRadius,
    this.period = const Duration(milliseconds: 3600),
    this.sweep = const Duration(milliseconds: 1100),
    this.delay = const Duration(milliseconds: 900),
    this.color = const Color(0x8CFFFFFF),
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Duration period;
  final Duration sweep;
  final Duration delay;
  final Color color;

  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      0,
      widget.sweep.inMilliseconds / widget.period.inMilliseconds,
      curve: Curves.easeInOutSine,
    ),
  );

  Timer? _start;

  @override
  void initState() {
    super.initState();
    _start = Timer(widget.delay, _controller.repeat);
  }

  @override
  void dispose() {
    _start?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: widget.borderRadius,
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) {
                  final t = _progress.value;
                  if (t == 0 || t == 1) return const SizedBox.shrink();
                  return FractionalTranslation(
                    translation: Offset(-1 + 2 * t, 0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: const Alignment(-1, -0.4),
                          end: const Alignment(1, 0.4),
                          colors: [
                            widget.color.withValues(alpha: 0),
                            widget.color,
                            widget.color.withValues(alpha: 0),
                          ],
                          stops: const [0.3, 0.5, 0.7],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
