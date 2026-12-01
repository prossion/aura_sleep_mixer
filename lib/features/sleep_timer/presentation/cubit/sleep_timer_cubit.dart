import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../mixer/presentation/cubit/mixer_cubit.dart';

class SleepTimerState extends Equatable {
  const SleepTimerState({
    this.selected = const Duration(minutes: 30),
    this.remaining = Duration.zero,
    this.running = false,
    this.fadeOut = true,
  });
  final Duration selected, remaining;
  final bool running, fadeOut;
  SleepTimerState copyWith({
    Duration? selected,
    Duration? remaining,
    bool? running,
    bool? fadeOut,
  }) => SleepTimerState(
    selected: selected ?? this.selected,
    remaining: remaining ?? this.remaining,
    running: running ?? this.running,
    fadeOut: fadeOut ?? this.fadeOut,
  );
  @override
  List<Object> get props => [selected, remaining, running, fadeOut];
}

class SleepTimerCubit extends Cubit<SleepTimerState> {
  SleepTimerCubit(this._mixer) : super(const SleepTimerState());
  final MixerCubit _mixer;
  Timer? _timer;
  DateTime? _deadline;
  void select(Duration value) => emit(state.copyWith(selected: value));
  void setFade(bool value) => emit(state.copyWith(fadeOut: value));
  void start() {
    if (state.selected == Duration.zero) return;
    _timer?.cancel();
    _mixer.setFadeGain(1);
    _deadline = DateTime.now().add(state.selected);
    emit(state.copyWith(remaining: state.selected, running: true));
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  Future<void> _tick() async {
    final next = (_deadline ?? DateTime.now()).difference(DateTime.now());
    if (next <= Duration.zero) {
      _timer?.cancel();
      _deadline = null;
      await _mixer.setFadeGain(1);
      if (_mixer.state.isPlaying) await _mixer.togglePlay();
      emit(state.copyWith(remaining: Duration.zero, running: false));
      return;
    }
    if (state.fadeOut && next.inMilliseconds <= 20000) {
      await _mixer.setFadeGain((next.inMilliseconds / 20000).clamp(0, 1));
    }
    emit(state.copyWith(remaining: next));
  }

  Future<void> cancel() async {
    _timer?.cancel();
    _deadline = null;
    await _mixer.setFadeGain(1);
    emit(state.copyWith(remaining: Duration.zero, running: false));
  }

  Future<void> reset() async {
    await cancel();
    emit(const SleepTimerState());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
