import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/age_breakdown.dart';

typedef Clock = DateTime Function();

class AgeClockCubit extends Cubit<AgeBreakdown?> {
  AgeClockCubit({Clock? clock, this.tick = const Duration(seconds: 1)})
    : _clock = clock ?? DateTime.now,
      super(null);

  final Clock _clock;
  final Duration tick;
  Timer? _timer;
  DateTime? _birth;

  void start(DateTime birth) {
    if (_birth == birth && _timer != null) return;
    _birth = birth;
    _timer?.cancel();
    _emitNow();
    _timer = Timer.periodic(tick, (_) => _emitNow());
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  void resume() {
    final birth = _birth;
    if (birth != null && _timer == null) {
      _emitNow();
      _timer = Timer.periodic(tick, (_) => _emitNow());
    }
  }

  void _emitNow() {
    final birth = _birth;
    if (birth == null || isClosed) return;
    emit(AgeBreakdown.between(birth, _clock()));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
