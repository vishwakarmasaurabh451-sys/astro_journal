import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/ornaments.dart';

class SwapText extends StatelessWidget {
  const SwapText(
    this.text, {
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final int? maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: Text(
        text,
        key: ValueKey(text),
        style: style,
        maxLines: maxLines,
        textAlign: textAlign,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      ),
    );
  }
}

class FocusOfDayCard extends StatelessWidget {
  const FocusOfDayCard({super.key, required this.focus});

  final String focus;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 352.r,
      height: 64.r,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          const DesignImage(AppAssets.focusCardBg, width: 352, height: 64),
          Padding(
            padding: EdgeInsets.only(left: 15.r),
            child: Row(
              children: [
                Text('Focus of the day:', style: AppText.focusLabel),
                SizedBox(width: 8.r),
                SwapText(focus, style: AppText.focusValue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HoroscopeTextCard extends StatelessWidget {
  const HoroscopeTextCard({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 352.r,
      height: 168.r,
      child: Stack(
        children: [
          const DesignImage(
            AppAssets.insightsHoroscopeCardBg,
            width: 352,
            height: 168,
          ),
          Positioned(
            left: 17.r,
            top: 26.r,
            child: SwapText(title, style: AppText.insightCardTitle),
          ),
          Positioned(
            left: 17.r,
            top: 54.2.r,
            width: 310.r,
            child: SwapText(body, style: AppText.insightCardBody, maxLines: 4),
          ),
        ],
      ),
    );
  }
}

class LuckRow extends StatelessWidget {
  const LuckRow({super.key, required this.direction, required this.colour});

  final String direction;
  final String colour;

  static const double height = 165;

  @override
  Widget build(BuildContext context) {
    Widget centred(double cx, double top, Widget child) => Positioned(
      left: (cx - 100).r,
      width: 200.r,
      top: top.r,
      child: Center(child: child),
    );
    return SizedBox(
      width: 402.r,
      height: height.r,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: -21.2.r,
            child: const DesignImage(
              AppAssets.compass,
              width: 230,
              height: 200,
            ),
          ),
          Positioned(
            left: 190.r,
            top: -21.2.r,
            child: const DesignImage(
              AppAssets.luckyClover,
              width: 212,
              height: 200,
            ),
          ),
          centred(
            113.1,
            0,
            Text('Favourable Direction', style: AppText.luckTitle),
          ),
          centred(292.4, 0, Text('Lucky Colour', style: AppText.luckTitle)),
          centred(
            114.6,
            150.3,
            DottedLabel(child: SwapText(direction, style: AppText.luckValue)),
          ),
          centred(
            290.4,
            150.3,
            DottedLabel(child: SwapText(colour, style: AppText.luckValue)),
          ),
        ],
      ),
    );
  }
}

class FunFactsCard extends StatelessWidget {
  const FunFactsCard({super.key, required this.fact});

  final String fact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 388.r,
      height: 195.r,
      child: Stack(
        children: [
          const DesignImage(AppAssets.funFactsBg, width: 388, height: 195),
          Positioned(
            left: 36.3.r,
            top: 44.3.r,
            child: Text('Fun Facts', style: AppText.funFactsTitle),
          ),
          Positioned(
            left: 36.5.r,
            top: 74.r,
            width: 304.r,
            child: SwapText(fact, style: AppText.funFactsBody, maxLines: 3),
          ),
        ],
      ),
    );
  }
}

class DestinySection extends StatefulWidget {
  const DestinySection({
    super.key,
    required this.number,
    required this.archetype,
  });

  final int number;
  final String archetype;

  @override
  State<DestinySection> createState() => _DestinySectionState();
}

class _DestinySectionState extends State<DestinySection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _count = CurvedAnimation(
    parent: _reveal,
    curve: const Interval(0, 0.75, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _pop = CurvedAnimation(
    parent: _reveal,
    curve: const Interval(0.1, 0.8, curve: Curves.elasticOut),
  );
  late final Animation<double> _caption = CurvedAnimation(
    parent: _reveal,
    curve: const Interval(0.55, 1, curve: Curves.easeOut),
  );

  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_scheduleCheck);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_scheduleCheck);
    _scheduleCheck();
  }

  bool _checkScheduled = false;

  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      _checkVisible();
    });
  }

  void _checkVisible() {
    if (!mounted || _reveal.isAnimating || _reveal.isCompleted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    if (top + box.size.height * 0.25 < screen) {
      _position?.removeListener(_scheduleCheck);
      _reveal.forward();
    }
  }

  @override
  void didUpdateWidget(DestinySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.number != widget.number && _reveal.isCompleted) {
      _reveal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_scheduleCheck);
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final number = widget.number;
    return SizedBox(
      width: 402.r,
      height: 300.r,
      child: Stack(
        children: [
          const DesignImage(
            AppAssets.destinyIllustration,
            width: 402,
            height: 300,
          ),
          Positioned(
            left: 173.7.r,
            top: 56.r,
            width: 60.r,
            height: 40.r,
            child: AnimatedBuilder(
              animation: _reveal,
              builder: (context, _) {
                final shown = (1 + (number - 1) * _count.value).round();
                return Opacity(
                  opacity: _count.value.clamp(0, 1),
                  child: Transform.scale(
                    scale: 0.4 + 0.6 * _pop.value,
                    child: Center(
                      child: Text('$shown', style: AppText.destinyNumber),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 241.1.r,
            child: FadeTransition(
              opacity: _caption,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(_caption),
                child: Column(
                  children: [
                    Text('Destiny Number $number', style: AppText.destinyTitle),
                    SizedBox(height: 1.r),
                    Text(widget.archetype, style: AppText.destinySubtitle),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
