import '../../../../core/domain/zodiac_sign.dart';
import '../../domain/entities/insights.dart';
import '../../domain/repositories/insights_repository.dart';
import '../datasources/insights_local_data_source.dart';

class InsightsRepositoryImpl implements InsightsRepository {
  InsightsRepositoryImpl(this._dataSource);

  final InsightsLocalDataSource _dataSource;
  Future<Map<String, dynamic>>? _profileJson;
  final Map<InsightPeriod, InsightReport> _reportCache = {};

  Future<Map<String, dynamic>> _profile() =>
      _profileJson ??= _dataSource.fetchProfile();

  @override
  Future<AstroProfile> getProfile() async {
    final json = await _profile();
    return AstroProfile(
      fullName: json['full_name'] as String,
      birthDate: DateTime.parse(json['birth_date'] as String),
      sunSign: ZodiacSign.fromName(json['sun_sign'] as String),
      moonSign: ZodiacSign.fromName(json['moon_sign'] as String),
    );
  }

  @override
  Future<DestinyNumber> getDestinyNumber() async {
    final json = await _profile();
    return DestinyNumber(
      value: json['destiny_number'] as int,
      archetype: json['destiny_archetype'] as String,
    );
  }

  @override
  Future<InsightReport> getReport(InsightPeriod period) async {
    final cached = _reportCache[period];
    if (cached != null) return cached;
    final json = await _dataSource.fetchReport(period.name);
    return _reportCache[period] = InsightReport(
      period: InsightPeriod.values.byName(json['period'] as String),
      focusArea: json['focus_area'] as String,
      horoscope: json['horoscope'] as String,
      favourableDirection: json['favourable_direction'] as String,
      luckyColour: json['lucky_colour'] as String,
      funFact: json['fun_fact'] as String,
      luckyNumber: json['lucky_number'] as int,
      guidance: json['guidance'] as String,
    );
  }
}
