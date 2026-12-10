import 'package:equatable/equatable.dart';

class JournalEntry extends Equatable {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  bool isIn(DateTime month) =>
      createdAt.year == month.year && createdAt.month == month.month;

  @override
  List<Object> get props => [id, title, body, createdAt];
}
