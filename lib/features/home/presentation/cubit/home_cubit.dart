import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/home_overview.dart';
import '../../domain/usecases/get_home_overview.dart';

enum HomeStatus { loading, ready, failure }

class HomeState extends Equatable {
  const HomeState({this.status = HomeStatus.loading, this.overview});

  final HomeStatus status;
  final HomeOverview? overview;

  @override
  List<Object?> get props => [status, overview];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getOverview) : super(const HomeState());

  final GetHomeOverview _getOverview;

  Future<void> load() async {
    emit(HomeState(overview: state.overview));
    try {
      final overview = await _getOverview();
      emit(HomeState(status: HomeStatus.ready, overview: overview));
    } catch (_) {
      emit(HomeState(status: HomeStatus.failure, overview: state.overview));
    }
  }
}
