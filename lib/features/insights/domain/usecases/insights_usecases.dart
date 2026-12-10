import 'package:equatable/equatable.dart';

import '../../../../core/domain/use_case.dart';
import '../entities/insights.dart';
import '../repositories/insights_repository.dart';

class InsightsOverview extends Equatable {
  const InsightsOverview({required this.profile, required this.destiny});

  final AstroProfile profile;
  final DestinyNumber destiny;

  @override
  List<Object> get props => [profile, destiny];
}

class GetInsightsOverview implements UseCase<InsightsOverview, NoParams> {
  const GetInsightsOverview(this._repository);

  final InsightsRepository _repository;

  @override
  Future<InsightsOverview> call([NoParams params = const NoParams()]) async {
    final (profile, destiny) = await (
      _repository.getProfile(),
      _repository.getDestinyNumber(),
    ).wait;
    return InsightsOverview(profile: profile, destiny: destiny);
  }
}

class GetInsightReport implements UseCase<InsightReport, InsightPeriod> {
  const GetInsightReport(this._repository);

  final InsightsRepository _repository;

  @override
  Future<InsightReport> call(InsightPeriod period) =>
      _repository.getReport(period);
}
