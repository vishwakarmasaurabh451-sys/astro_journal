import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';
import '../datasources/journal_local_data_source.dart';

class JournalRepositoryImpl implements JournalRepository {
  const JournalRepositoryImpl(this._dataSource);

  final JournalLocalDataSource _dataSource;

  @override
  Future<List<JournalEntry>> getEntries() async =>
      (await _dataSource.fetchEntries()).map(_fromJson).toList();

  @override
  Future<JournalEntry> addEntry({
    required String title,
    required String body,
    required DateTime createdAt,
  }) async {
    final row = await _dataSource.insertEntry({
      'title': title,
      'body': body,
      'created_at': createdAt.toIso8601String(),
    });
    return _fromJson(row);
  }

  static JournalEntry _fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}
