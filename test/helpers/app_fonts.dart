import 'package:flutter/services.dart';

Future<void> loadAppFonts() async {
  const families = {
    'Geist': ['Regular', 'Medium', 'SemiBold', 'Bold'],
    'Satoshi': ['Regular', 'Medium', 'Bold'],
    'Chillax': ['Regular', 'Medium', 'Semibold'],
    'Oswald': ['Variable'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final style in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/${entry.key}-$style.ttf'));
    }
    await loader.load();
  }
}
