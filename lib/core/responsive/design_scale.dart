import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class DesignScale {
  static const double designWidth = 402;
  static const double maxContentWidth = 520;
  static const double _minScale = 0.8;
  static const double _maxScale = maxContentWidth / designWidth;

  static double _factor = 1;

  static double get factor => _factor;

  static double resolve(double availableWidth) {
    final width = math.min(availableWidth, maxContentWidth);
    return (width / designWidth).clamp(_minScale, _maxScale);
  }

  @visibleForTesting
  static set debugFactor(double value) => _factor = value;
}

extension DesignUnits on num {
  double get r => this * DesignScale._factor;
}

class DesignScaleScope extends StatelessWidget {
  const DesignScaleScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final factor = DesignScale.resolve(constraints.maxWidth);
        DesignScale._factor = factor;
        final width = math.min(
          constraints.maxWidth,
          DesignScale.designWidth * factor,
        );
        return ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Center(
            child: SizedBox(
              width: width,
              child: KeyedSubtree(key: ValueKey<double>(factor), child: child),
            ),
          ),
        );
      },
    );
  }
}
