import '../entities/journal_entry.dart';

abstract interface class JournalRepository {
  Future<List<JournalEntry>> getEntries();

  Future<JournalEntry> addEntry({
    required String title,
    required String body,
    required DateTime createdAt,
  });
}
