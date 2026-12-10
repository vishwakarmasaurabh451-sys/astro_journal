import '../../../../core/domain/zodiac_sign.dart';
import '../../domain/entities/home_overview.dart';

abstract final class HomeOverviewModel {
  static HomeOverview fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>;
    final horoscope = json['horoscope'] as Map<String, dynamic>;
    final numerology = json['numerology'] as Map<String, dynamic>;
    final goals = (json['goals'] as List).cast<Map<String, dynamic>>();

    return HomeOverview(
      profile: UserProfile(
        firstName: profile['first_name'] as String,
        birthDateTime: DateTime.parse(profile['birth_date_time'] as String),
        sunSign: ZodiacSign.fromName(profile['sun_sign'] as String),
        element: profile['element'] as String,
        modality: profile['modality'] as String,
        rulingPlanet: profile['ruling_planet'] as String,
      ),
      goals: [
        for (final g in goals)
          Goal(id: g['id'] as String, title: g['title'] as String),
      ],
      horoscope: DailyHoroscope(
        sign: ZodiacSign.fromName(horoscope['sign'] as String),
        date: DateTime.parse(horoscope['date'] as String),
        summary: horoscope['summary'] as String,
      ),
      numerology: NumerologyReading(
        luckyNumber: numerology['lucky_number'] as int,
        guidance: numerology['guidance'] as String,
      ),
    );
  }
}
