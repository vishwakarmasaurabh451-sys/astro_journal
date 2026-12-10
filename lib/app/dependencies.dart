import '../features/home/data/datasources/home_local_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/home/domain/usecases/get_home_overview.dart';
import '../features/insights/data/datasources/insights_local_data_source.dart';
import '../features/insights/data/repositories/insights_repository_impl.dart';
import '../features/insights/domain/repositories/insights_repository.dart';
import '../features/insights/domain/usecases/insights_usecases.dart';
import '../features/journal/data/datasources/journal_local_data_source.dart';
import '../features/journal/data/repositories/journal_repository_impl.dart';
import '../features/journal/domain/repositories/journal_repository.dart';
import '../features/journal/domain/usecases/journal_usecases.dart';

class AppDependencies {
  AppDependencies({
    HomeRepository? homeRepository,
    JournalRepository? journalRepository,
    InsightsRepository? insightsRepository,
  }) : homeRepository =
           homeRepository ?? const HomeRepositoryImpl(HomeMockDataSource()),
       journalRepository =
           journalRepository ??
           JournalRepositoryImpl(JournalMemoryDataSource()),
       insightsRepository =
           insightsRepository ??
           InsightsRepositoryImpl(const InsightsMockDataSource());

  final HomeRepository homeRepository;
  final JournalRepository journalRepository;
  final InsightsRepository insightsRepository;

  GetHomeOverview get getHomeOverview => GetHomeOverview(homeRepository);
  GetJournalEntries get getJournalEntries =>
      GetJournalEntries(journalRepository);
  AddJournalEntry get addJournalEntry => AddJournalEntry(journalRepository);
  GetInsightsOverview get getInsightsOverview =>
      GetInsightsOverview(insightsRepository);
  GetInsightReport get getInsightReport => GetInsightReport(insightsRepository);
}
