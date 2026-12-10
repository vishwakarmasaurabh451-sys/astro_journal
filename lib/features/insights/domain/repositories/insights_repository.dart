import '../entities/insights.dart';

abstract interface class InsightsRepository {
  Future<AstroProfile> getProfile();

  Future<DestinyNumber> getDestinyNumber();

  Future<InsightReport> getReport(InsightPeriod period);
}
