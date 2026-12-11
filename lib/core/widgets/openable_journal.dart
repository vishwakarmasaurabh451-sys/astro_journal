import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/app_assets.dart';
import '../responsive/design_scale.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'design_image.dart';
import 'journal_cover.dart';
import 'line_icons.dart';
import 'ornaments.dart';
import 'pressable.dart';

class OpenableJournal extends StatefulWidget {
  const OpenableJournal({
    super.key,
    this.onWrite,
    this.onOpened,
    this.now = DateTime.now,
  });

  final VoidCallback? onWrite;

  final VoidCallback? onOpened;
  final DateTime Function() now;

  @override
  State<OpenableJournal> createState() => _OpenableJournalState();
}

class _OpenableJournalState extends State<OpenableJournal>
    with TickerProviderStateMixin {
  static const _hinge = 178 / 1158;
  static const _right = 1105 / 1158;
  static const _top = 30 / 1335;
  static const _bottom = 1285 / 1335;

  static const _peekLift = 0.22;
  static const _peekPeriod = Duration(milliseconds: 6500);
  static const _peekLength = Duration(milliseconds: 1300);

  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
    reverseDuration: const Duration(milliseconds: 550),
  )..addStatusListener(_onStatus);
  late final Animation<double> _swing = CurvedAnimation(
    parent: _open,
    curve: Curves.easeInOutCubic,
    reverseCurve: Curves.easeInOutCubic.flipped,
  );
  late final Animation<double> _content = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.55, 1, curve: Curves.easeOut),
  );

  late final AnimationController _peek = AnimationController(
    vsync: this,
    duration: _peekPeriod,
  );
  late final Animation<double> _peekLiftAnim =
      TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween(
            begin: 0.0,
            end: _peekLift,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
          weight: 45,
        ),
        TweenSequenceItem(
          tween: Tween(
            begin: _peekLift,
            end: 0.0,
          ).chain(CurveTween(curve: Curves.bounceOut)),
          weight: 55,
        ),
      ]).animate(
        CurvedAnimation(
          parent: _peek,
          curve: Interval(
            0,
            _peekLength.inMilliseconds / _peekPeriod.inMilliseconds,
          ),
        ),
      );

  Timer? _startPeek;

  @override
  void initState() {
    super.initState();
    _schedulePeek(5000);
  }

  void _schedulePeek(int delayMs) {
    _startPeek?.cancel();
    _startPeek = Timer(Duration(milliseconds: delayMs), () {
      if (mounted && _open.isDismissed) {
        _peek
          ..value = 0
          ..repeat();
      }
    });
  }

  bool get _isOpen =>
      _open.status == AnimationStatus.completed ||
      _open.status == AnimationStatus.forward;

  void _toggle() {
    if (_isOpen) {
      _open.reverse();
    } else {
      _startPeek?.cancel();
      _peek
        ..stop()
        ..value = 0;
      _open.forward();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.onOpened != null) {
      widget.onOpened!();
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _open.value = 0;
      });
    }
    if (status == AnimationStatus.dismissed) _schedulePeek(2500);
  }

  @override
  void dispose() {
    _startPeek?.cancel();
    _open.dispose();
    _peek.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = JournalCover.width.r;
    final h = JournalCover.height.r;
    const cover = DesignImage(
      AppAssets.journalCover,
      width: JournalCover.width,
      height: JournalCover.height,
    );

    return Semantics(
      button: true,
      label: 'Saniya’s journal',
      hint: widget.onOpened == null ? 'Tap to open or close' : 'Tap to open',
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: Listenable.merge([_open, _peek]),
          builder: (context, _) {
            final closed = _open.isDismissed;
            final t = closed ? _peekLiftAnim.value : _swing.value;
            if (closed && t == 0) {
              return Pressable(
                onTap: _toggle,
                pressedScale: 0.98,
                child: cover,
              );
            }
            final angle = t * math.pi / 2;
            final book = Stack(
              children: [
                Positioned(
                  left: w * _hinge - 6.r,
                  right: w * (1 - _right),
                  top: h * _top,
                  bottom: h * (1 - _bottom),
                  child: IgnorePointer(
                    ignoring: closed,
                    child: _Page(
                      date: widget.now(),
                      content: _content,
                      shadow: 1 - t,
                      onClose: _toggle,
                      onWrite: widget.onWrite,
                    ),
                  ),
                ),
                if (t < 0.98)
                  Positioned.fill(
                    child: Transform(
                      alignment: const FractionalOffset(_hinge, 0.5),
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0011)
                        ..rotateY(angle),
                      child: ClipRect(
                        clipper: const _FractionClipper(_hinge, 1),
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            Colors.black.withValues(alpha: 0.45 * t),
                            BlendMode.srcATop,
                          ),
                          child: cover,
                        ),
                      ),
                    ),
                  ),
                const ClipRect(
                  clipper: _FractionClipper(0, _hinge),
                  child: cover,
                ),
              ],
            );
            return closed
                ? Pressable(onTap: _toggle, pressedScale: 0.98, child: book)
                : book;
          },
        ),
      ),
    );
  }
}

class _FractionClipper extends CustomClipper<Rect> {
  const _FractionClipper(this.start, this.end);

  final double start;
  final double end;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * start, 0, size.width * end, size.height);

  @override
  bool shouldReclip(_FractionClipper old) =>
      old.start != start || old.end != end;
}

class _Page extends StatelessWidget {
  const _Page({
    required this.date,
    required this.content,
    required this.shadow,
    required this.onClose,
    this.onWrite,
  });

  final DateTime date;
  final Animation<double> content;

  final double shadow;
  final VoidCallback onClose;
  final VoidCallback? onWrite;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.horizontal(right: Radius.circular(14.r));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.yellow11,
          borderRadius: radius,
          border: Border.all(color: AppColors.chipBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0x22000000),
              blurRadius: 12.r,
              offset: Offset(0, 4.r),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _RuledLines())),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.35 * shadow),
                          Colors.black.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.6],
                      ),
                    ),
                  ),
                ),
              ),
              FadeTransition(
                opacity: content,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(content),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(34.r, 40.r, 22.r, 24.r),
                    child: Column(
                      children: [
                        Text('Today’s Page', style: AppText.recentEntries),
                        SizedBox(height: 4.r),
                        Text(
                          DateFormat('EEEE, d MMMM').format(date),
                          style: AppText.cardSubtitle,
                        ),
                        SizedBox(height: 18.r),
                        const DividerOrnament(),
                        SizedBox(height: 26.r),
                        Text(
                          'What’s written in your\nstars today?',
                          textAlign: TextAlign.center,
                          style: AppText.journalSubtitle,
                        ),
                        const Spacer(),
                        Pressable(
                          onTap: onWrite,
                          semanticLabel: 'Write an entry',
                          child: Container(
                            height: 38.r,
                            padding: EdgeInsets.symmetric(horizontal: 22.r),
                            decoration: BoxDecoration(
                              color: AppColors.teal,
                              borderRadius: BorderRadius.circular(19.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const PlusIcon(
                                  size: 11.5,
                                  color: AppColors.white,
                                  stroke: 1.5,
                                ),
                                SizedBox(width: 8.r),
                                Text(
                                  'Write an entry',
                                  style: AppText.outlineButton,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 14.r),
                        Text('Tap the page to close', style: AppText.entryTime),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuledLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gap = 28.r;
    final line = Paint()
      ..color = AppColors.chipBorder
      ..strokeWidth = 1;
    for (var y = 122.r; y < size.height - gap; y += gap) {
      canvas.drawLine(Offset(18.r, y), Offset(size.width - 14.r, y), line);
    }
    canvas.drawLine(
      Offset(26.r, 0),
      Offset(26.r, size.height),
      Paint()
        ..color = const Color(0x33E57373)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_RuledLines oldDelegate) => false;
}
