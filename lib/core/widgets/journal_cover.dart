import 'package:flutter/widgets.dart';

import '../constants/app_assets.dart';
import 'design_image.dart';

class JournalCover extends StatelessWidget {
  const JournalCover({super.key});

  static const heroTag = 'journal-cover';
  static const double width = 386;
  static const double height = 445;

  @override
  Widget build(BuildContext context) {
    return const DesignImage(
      AppAssets.journalCover,
      width: width,
      height: height,
      semanticLabel: 'Saniya’s journal',
    );
  }
}
