import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/journal_entry.dart';
import '../../domain/usecases/journal_usecases.dart';

enum JournalStatus { loading, ready, failure }

class JournalState extends Equatable {
  const JournalState({
    required this.months,
    required this.selectedMonth,
    this.status = JournalStatus.loading,
    this.entries = const [],
    this.lastAddedId,
  });

  final List<DateTime> months;
  final DateTime selectedMonth;
  final JournalStatus status;

  final List<JournalEntry> entries;

  final String? lastAddedId;

  int get selectedIndex => months.indexOf(selectedMonth);

  List<JournalEntry> get visibleEntries =>
      entries.where((e) => e.isIn(selectedMonth)).toList(growable: false);

  JournalState copyWith({
    DateTime? selectedMonth,
    JournalStatus? status,
    List<JournalEntry>? entries,
    String? lastAddedId,
  }) {
    return JournalState(
      months: months,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      status: status ?? this.status,
      entries: entries ?? this.entries,
      lastAddedId: lastAddedId,
    );
  }

  @override
  List<Object?> get props => [
    months,
    selectedMonth,
    status,
    entries,
    lastAddedId,
  ];
}

class JournalCubit extends Cubit<JournalState> {
  JournalCubit({
    required this._getEntries,
    required this._addEntry,
    required List<DateTime> months,
    required DateTime initialMonth,
  }) : assert(months.contains(initialMonth)),
       super(JournalState(months: months, selectedMonth: initialMonth));

  final GetJournalEntries _getEntries;
  final AddJournalEntry _addEntry;

  static List<DateTime> monthRange(DateTime last, {int count = 7}) => [
    for (var i = count - 1; i >= 0; i--) DateTime(last.year, last.month - i),
  ];

  Future<void> load() async {
    emit(state.copyWith(status: JournalStatus.loading));
    try {
      final entries = await _getEntries();
      emit(state.copyWith(status: JournalStatus.ready, entries: entries));
    } catch (_) {
      emit(state.copyWith(status: JournalStatus.failure));
    }
  }

  void selectMonth(DateTime month) {
    if (month == state.selectedMonth || !state.months.contains(month)) return;
    emit(state.copyWith(selectedMonth: month));
  }

  void selectMonthAt(int index) {
    if (index < 0 || index >= state.months.length) return;
    selectMonth(state.months[index]);
  }

  Future<bool> addEntry({
    required String title,
    required String body,
    required DateTime at,
  }) async {
    try {
      final entry = await _addEntry(
        AddJournalEntryParams(title: title, body: body, createdAt: at),
      );
      final entries = [entry, ...state.entries]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final month = DateTime(at.year, at.month);
      emit(
        state.copyWith(
          entries: entries,
          selectedMonth: state.months.contains(month)
              ? month
              : state.selectedMonth,
          lastAddedId: entry.id,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
