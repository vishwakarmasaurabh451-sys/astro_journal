import '../../../../core/domain/use_case.dart';
import '../entities/home_overview.dart';
import '../repositories/home_repository.dart';

class GetHomeOverview implements UseCase<HomeOverview, NoParams> {
  const GetHomeOverview(this._repository);

  final HomeRepository _repository;

  @override
  Future<HomeOverview> call([NoParams params = const NoParams()]) =>
      _repository.getOverview();
}
