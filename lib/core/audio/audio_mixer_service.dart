import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import '../models/models.dart';

abstract class AudioMixerService {
  Future<void> configure();
  Future<void> addSound(SoundModel sound, double volume, bool play);
  Future<void> removeSound(String id);
  Future<void> play();
  Future<void> pause();
  Future<void> setSoundVolume(String id, double volume, bool enabled);
  Future<void> setMasterVolume(double volume);
  Future<void> dispose();
}

class JustAudioMixerService implements AudioMixerService {
  final Map<String, AudioPlayer> _players = {};
  final Map<String, double> _volumes = {};
  final Map<String, bool> _enabled = {};
  double _master = 1;
  bool _playing = false;
  @override
  Future<void> configure() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    session.interruptionEventStream.listen((event) {
      if (event.begin) pause();
    });
  }

  @override
  Future<void> addSound(SoundModel sound, double volume, bool play) async {
    if (_players.containsKey(sound.id)) return;
    final player = AudioPlayer();
    _players[sound.id] = player;
    _volumes[sound.id] = volume;
    _enabled[sound.id] = true;
    try {
      await player.setAsset(sound.assetPath);
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(volume * _master);
      if (play || _playing) player.play();
    } catch (_) {
      await player.dispose();
      _players.remove(sound.id);
      _volumes.remove(sound.id);
      _enabled.remove(sound.id);
      rethrow;
    }
  }

  @override
  Future<void> removeSound(String id) async {
    final player = _players.remove(id);
    _volumes.remove(id);
    _enabled.remove(id);
    await player?.dispose();
  }

  @override
  Future<void> play() async {
    _playing = true;
    for (final entry in _players.entries) {
      if (_enabled[entry.key] ?? true) entry.value.play();
    }
  }

  @override
  Future<void> pause() async {
    _playing = false;
    await Future.wait(_players.values.map((e) => e.pause()));
  }

  @override
  Future<void> setSoundVolume(String id, double volume, bool enabled) async {
    _volumes[id] = volume;
    _enabled[id] = enabled;
    await _players[id]?.setVolume(enabled ? volume * _master : 0);
  }

  @override
  Future<void> setMasterVolume(double volume) async {
    _master = volume;
    await Future.wait(
      _players.entries.map(
        (e) => e.value.setVolume(
          (_enabled[e.key] ?? true) ? (_volumes[e.key] ?? .7) * volume : 0,
        ),
      ),
    );
  }

  @override
  Future<void> dispose() async {
    await Future.wait(_players.values.map((e) => e.dispose()));
    _players.clear();
  }
}
