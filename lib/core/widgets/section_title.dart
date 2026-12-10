import 'package:flutter/widgets.dart';

import '../theme/app_typography.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text.toUpperCase(), style: AppText.sectionTitle),
    );
  }
}
