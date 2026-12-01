import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:volume_controller/volume_controller.dart';
import '../../../../core/audio/audio_mixer_service.dart';
import '../../../../core/models/models.dart';
import '../../../../core/storage/local_store.dart';

class MixerState extends Equatable {
  const MixerState({
    required this.sounds,
    required this.masterVolume,
    required this.isPlaying,
    this.error,
  });
  final List<ActiveSound> sounds;
  final double masterVolume;
  final bool isPlaying;
  final String? error;
  MixerState copyWith({
    List<ActiveSound>? sounds,
    double? masterVolume,
    bool? isPlaying,
    String? error,
    bool clearError = false,
  }) => MixerState(
    sounds: sounds ?? this.sounds,
    masterVolume: masterVolume ?? this.masterVolume,
    isPlaying: isPlaying ?? this.isPlaying,
    error: clearError ? null : error ?? this.error,
  );
  @override
  List<Object?> get props => [sounds, masterVolume, isPlaying, error];
}

class MixerCubit extends Cubit<MixerState> {
  MixerCubit(this._audio, this._store)
    : super(
        MixerState(
          sounds: _store.activeSounds,
          masterVolume: _store.masterVolume,
          isPlaying: false,
        ),
      ) {
    _restore();
  }
  final AudioMixerService _audio;
  final LocalStore _store;
  Future<void> _restore() async {
    for (final active in state.sounds) {
      try {
        await _audio.addSound(active.sound, active.volume, false);
        await _audio.setSoundVolume(
          active.sound.id,
          active.volume,
          active.enabled,
        );
      } catch (_) {
        emit(
          state.copyWith(error: '${active.sound.name} audio is unavailable.'),
        );
      }
    }
    await _audio.setMasterVolume(1);
    try {
      VolumeController.instance.addListener(
        _onSystemVolumeChanged,
        fetchInitialVolume: true,
      );
    } catch (_) {}
  }

  void _onSystemVolumeChanged(double value) {
    if (isClosed) return;
    final normalized = value.clamp(0.0, 1.0);
    emit(state.copyWith(masterVolume: normalized));
    _store.saveMasterVolume(normalized);
  }

  Future<bool> toggle(SoundModel sound) async {
    ActiveSound? existing;
    for (final item in state.sounds) {
      if (item.sound.id == sound.id) existing = item;
    }
    if (existing != null) {
      await remove(sound.id);
      return true;
    }
    if (state.sounds.length >= 5) {
      emit(state.copyWith(error: 'Your mix can include up to 5 sounds.'));
      return false;
    }
    try {
      await _audio.addSound(sound, .7, state.isPlaying);
      final next = [...state.sounds, ActiveSound(sound: sound)];
      emit(state.copyWith(sounds: next, clearError: true));
      await _store.saveActiveSounds(next);
      HapticFeedback.selectionClick();
      return true;
    } catch (_) {
      emit(state.copyWith(error: '${sound.name} could not be loaded.'));
      return false;
    }
  }

  Future<void> remove(String id) async {
    await _audio.removeSound(id);
    final next = state.sounds.where((e) => e.sound.id != id).toList();
    emit(state.copyWith(sounds: next));
    await _store.saveActiveSounds(next);
  }

  Future<void> togglePlay() async {
    state.isPlaying ? await _audio.pause() : await _audio.play();
    emit(state.copyWith(isPlaying: !state.isPlaying));
    HapticFeedback.lightImpact();
  }

  Future<void> setMaster(double value, {bool persist = true}) async {
    emit(state.copyWith(masterVolume: value));
    try {
      await VolumeController.instance.setVolume(value);
    } catch (_) {
      await _audio.setMasterVolume(value);
    }
    if (persist) await _store.saveMasterVolume(value);
  }

  Future<void> setFadeGain(double value) =>
      _audio.setMasterVolume(value.clamp(0.0, 1.0));

  Future<void> updateSound(String id, {double? volume, bool? enabled}) async {
    final next = state.sounds
        .map(
          (e) => e.sound.id == id
              ? e.copyWith(volume: volume, enabled: enabled)
              : e,
        )
        .toList();
    final active = next.firstWhere((e) => e.sound.id == id);
    emit(state.copyWith(sounds: next));
    await _audio.setSoundVolume(id, active.volume, active.enabled);
    await _store.saveActiveSounds(next);
  }

  Future<void> loadMix(SavedMix mix) async {
    for (final active in state.sounds) {
      await _audio.removeSound(active.sound.id);
    }
    final restored = <ActiveSound>[];
    for (final active in mix.sounds.take(5)) {
      try {
        await _audio.addSound(active.sound, active.volume, state.isPlaying);
        await _audio.setSoundVolume(
          active.sound.id,
          active.volume,
          active.enabled,
        );
        restored.add(active);
      } catch (_) {
        emit(
          state.copyWith(error: '${active.sound.name} could not be loaded.'),
        );
      }
    }
    emit(state.copyWith(sounds: restored));
    await _store.saveActiveSounds(restored);
    HapticFeedback.lightImpact();
  }

  void clearError() => emit(state.copyWith(clearError: true));

  @override
  Future<void> close() {
    VolumeController.instance.removeListener();
    return super.close();
  }
}

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit(this._store) : super(_store.favorites);
  final LocalStore _store;
  void toggle(String id) {
    final next = {...state};
    next.contains(id) ? next.remove(id) : next.add(id);
    emit(next);
    _store.saveFavorites(next);
  }
}

class SavedMixesCubit extends Cubit<List<SavedMix>> {
  SavedMixesCubit(this._store) : super(_store.savedMixes);
  final LocalStore _store;
  Future<void> save(String name, List<ActiveSound> sounds) async {
    final next = [
      ...state,
      SavedMix(id: const Uuid().v4(), name: name, sounds: sounds),
    ];
    emit(next);
    await _store.saveMixes(next);
    HapticFeedback.lightImpact();
  }
}
