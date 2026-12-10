import 'package:equatable/equatable.dart';

import '../../../../core/domain/zodiac_sign.dart';

enum InsightPeriod {
  yesterday('Yesterday'),
  today('Today'),
  tomorrow('Tomorrow'),
  week('Week'),
  month('Month');

  const InsightPeriod(this.label);

  final String label;
}

class AstroProfile extends Equatable {
  const AstroProfile({
    required this.fullName,
    required this.birthDate,
    required this.sunSign,
    required this.moonSign,
  });

  final String fullName;
  final DateTime birthDate;
  final ZodiacSign sunSign;
  final ZodiacSign moonSign;

  @override
  List<Object> get props => [fullName, birthDate, sunSign, moonSign];
}

class DestinyNumber extends Equatable {
  const DestinyNumber({required this.value, required this.archetype});

  final int value;
  final String archetype;

  @override
  List<Object> get props => [value, archetype];
}

class InsightReport extends Equatable {
  const InsightReport({
    required this.period,
    required this.focusArea,
    required this.horoscope,
    required this.favourableDirection,
    required this.luckyColour,
    required this.funFact,
    required this.luckyNumber,
    required this.guidance,
  });

  final InsightPeriod period;
  final String focusArea;
  final String horoscope;
  final String favourableDirection;
  final String luckyColour;
  final String funFact;
  final int luckyNumber;
  final String guidance;

  @override
  List<Object> get props => [
    period,
    focusArea,
    horoscope,
    favourableDirection,
    luckyColour,
    funFact,
    luckyNumber,
    guidance,
  ];
}
