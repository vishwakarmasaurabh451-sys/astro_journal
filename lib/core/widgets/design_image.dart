import 'package:flutter/widgets.dart';

import '../responsive/design_scale.dart';

class DesignImage extends StatelessWidget {
  const DesignImage(
    this.asset, {
    super.key,
    required this.width,
    required this.height,
    this.fit = BoxFit.fill,
    this.color,
    this.semanticLabel,
  });

  final String asset;
  final double width;
  final double height;
  final BoxFit fit;

  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width.r,
      height: height.r,
      fit: fit,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
