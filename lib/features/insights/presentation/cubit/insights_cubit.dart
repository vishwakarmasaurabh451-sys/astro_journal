import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/insights.dart';
import '../../domain/usecases/insights_usecases.dart';

enum InsightsStatus { loading, ready, failure }

class InsightsState extends Equatable {
  const InsightsState({
    this.status = InsightsStatus.loading,
    this.period = InsightPeriod.today,
    this.overview,
    this.report,
  });

  final InsightsStatus status;

  final InsightPeriod period;
  final InsightsOverview? overview;

  final InsightReport? report;

  bool get isReady =>
      status == InsightsStatus.ready && overview != null && report != null;

  InsightsState copyWith({
    InsightsStatus? status,
    InsightPeriod? period,
    InsightsOverview? overview,
    InsightReport? report,
  }) {
    return InsightsState(
      status: status ?? this.status,
      period: period ?? this.period,
      overview: overview ?? this.overview,
      report: report ?? this.report,
    );
  }

  @override
  List<Object?> get props => [status, period, overview, report];
}

class InsightsCubit extends Cubit<InsightsState> {
  InsightsCubit({required this._getOverview, required this._getReport})
    : super(const InsightsState());

  final GetInsightsOverview _getOverview;
  final GetInsightReport _getReport;

  Future<void> load() async {
    emit(state.copyWith(status: InsightsStatus.loading));
    try {
      final (overview, report) = await (
        _getOverview(),
        _getReport(state.period),
      ).wait;
      emit(
        state.copyWith(
          status: InsightsStatus.ready,
          overview: overview,
          report: report,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: InsightsStatus.failure));
    }
  }

  Future<void> selectPeriod(InsightPeriod period) async {
    if (period == state.period) return;
    emit(state.copyWith(period: period));
    try {
      final report = await _getReport(period);
      if (state.period == period) {
        emit(state.copyWith(status: InsightsStatus.ready, report: report));
      }
    } catch (_) {
      if (state.period == period) {
        emit(state.copyWith(status: InsightsStatus.failure));
      }
    }
  }
}
