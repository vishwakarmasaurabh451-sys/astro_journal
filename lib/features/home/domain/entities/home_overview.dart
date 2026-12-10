import 'package:equatable/equatable.dart';

import '../../../../core/domain/zodiac_sign.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.firstName,
    required this.birthDateTime,
    required this.sunSign,
    required this.element,
    required this.modality,
    required this.rulingPlanet,
  });

  final String firstName;
  final DateTime birthDateTime;
  final ZodiacSign sunSign;
  final String element;
  final String modality;
  final String rulingPlanet;

  @override
  List<Object> get props => [
    firstName,
    birthDateTime,
    sunSign,
    element,
    modality,
    rulingPlanet,
  ];
}

class Goal extends Equatable {
  const Goal({required this.id, required this.title});

  final String id;
  final String title;

  @override
  List<Object> get props => [id, title];
}

class DailyHoroscope extends Equatable {
  const DailyHoroscope({
    required this.sign,
    required this.date,
    required this.summary,
  });

  final ZodiacSign sign;
  final DateTime date;
  final String summary;

  @override
  List<Object> get props => [sign, date, summary];
}

class NumerologyReading extends Equatable {
  const NumerologyReading({required this.luckyNumber, required this.guidance});

  final int luckyNumber;
  final String guidance;

  @override
  List<Object> get props => [luckyNumber, guidance];
}

class HomeOverview extends Equatable {
  const HomeOverview({
    required this.profile,
    required this.goals,
    required this.horoscope,
    required this.numerology,
  });

  final UserProfile profile;
  final List<Goal> goals;
  final DailyHoroscope horoscope;
  final NumerologyReading numerology;

  @override
  List<Object> get props => [profile, goals, horoscope, numerology];
}
