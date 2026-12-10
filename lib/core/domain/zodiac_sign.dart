enum ZodiacSign {
  aries('Aries'),
  taurus('Taurus'),
  gemini('Gemini'),
  cancer('Cancer'),
  leo('Leo'),
  virgo('Virgo'),
  libra('Libra'),
  scorpio('Scorpio'),
  sagittarius('Sagittarius'),
  capricorn('Capricorn'),
  aquarius('Aquarius'),
  pisces('Pisces');

  const ZodiacSign(this.label);

  final String label;

  static ZodiacSign fromName(String value) => ZodiacSign.values.firstWhere(
    (s) => s.name == value.toLowerCase(),
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown sign'),
  );
}
