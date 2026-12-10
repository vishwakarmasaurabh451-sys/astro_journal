import 'package:flutter/widgets.dart';

import 'design_scale.dart';

const double kDesignStatusBarHeight = 54;

const double kNavBarContentHeight = 54;

extension ScreenInsets on BuildContext {
  double get statusBarShift =>
      MediaQuery.paddingOf(this).top - kDesignStatusBarHeight.r;

  double designTop(double y) => y.r + statusBarShift;

  double get navBarHeight =>
      kNavBarContentHeight.r + MediaQuery.paddingOf(this).bottom;
}
