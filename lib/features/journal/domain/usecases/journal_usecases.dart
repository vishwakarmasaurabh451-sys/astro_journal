import '../../../../core/domain/use_case.dart';
import '../entities/journal_entry.dart';
import '../repositories/journal_repository.dart';

class GetJournalEntries implements UseCase<List<JournalEntry>, NoParams> {
  const GetJournalEntries(this._repository);

  final JournalRepository _repository;

  @override
  Future<List<JournalEntry>> call([NoParams params = const NoParams()]) async {
    final entries = await _repository.getEntries();
    return [...entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

class AddJournalEntryParams {
  const AddJournalEntryParams({
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String title;
  final String body;
  final DateTime createdAt;
}

class AddJournalEntry implements UseCase<JournalEntry, AddJournalEntryParams> {
  const AddJournalEntry(this._repository);

  final JournalRepository _repository;

  @override
  Future<JournalEntry> call(AddJournalEntryParams params) {
    final title = params.title.trim();
    if (title.isEmpty) {
      throw ArgumentError.value(params.title, 'title', 'must not be empty');
    }
    return _repository.addEntry(
      title: title,
      body: params.body.trim(),
      createdAt: params.createdAt,
    );
  }
}
