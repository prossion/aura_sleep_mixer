import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class LocalStore {
  LocalStore(this._preferences);
  final SharedPreferences _preferences;
  bool get onboardingCompleted =>
      _preferences.getBool('onboardingCompleted') ?? false;
  Future<void> completeOnboarding() =>
      _preferences.setBool('onboardingCompleted', true);
  bool get profileSetupCompleted =>
      _preferences.getBool('profileSetupCompleted') ?? false;
  String get userName => _preferences.getString('userName') ?? 'Sleeper';
  String get sleepGoal =>
      _preferences.getString('sleepGoal') ?? 'Sleep better every night';
  Future<void> saveProfile(String name, String goal) async {
    await _preferences.setString('userName', name);
    await _preferences.setString('sleepGoal', goal);
    await _preferences.setBool('profileSetupCompleted', true);
  }

  Set<String> get favorites =>
      (_preferences.getStringList('favoriteSoundIds') ??
              ['rain', 'ocean', 'forest'])
          .toSet();
  Future<void> saveFavorites(Set<String> ids) =>
      _preferences.setStringList('favoriteSoundIds', ids.toList());
  double get masterVolume => _preferences.getDouble('masterVolume') ?? .8;
  Future<void> saveMasterVolume(double value) =>
      _preferences.setDouble('masterVolume', value);
  List<ActiveSound> get activeSounds {
    final raw = _preferences.getString('lastActiveMix');
    if (raw == null) return [ActiveSound(sound: sounds.first)];
    try {
      return (jsonDecode(raw) as List)
          .map((item) {
            final map = item as Map<String, dynamic>;
            final sound = soundById(map['id'] as String);
            return sound == null
                ? null
                : ActiveSound(
                    sound: sound,
                    volume: (map['volume'] as num).toDouble(),
                    enabled: map['enabled'] as bool? ?? true,
                  );
          })
          .whereType<ActiveSound>()
          .take(5)
          .toList();
    } catch (_) {
      return [ActiveSound(sound: sounds.first)];
    }
  }

  Future<void> saveActiveSounds(List<ActiveSound> value) =>
      _preferences.setString(
        'lastActiveMix',
        jsonEncode(value.map((e) => e.toJson()).toList()),
      );
  List<SavedMix> get savedMixes {
    final raw = _preferences.getString('savedMixes');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) {
            final map = item as Map<String, dynamic>;
            final active = (map['sounds'] as List)
                .map((e) {
                  final data = e as Map<String, dynamic>;
                  final model = soundById(data['id'] as String);
                  return model == null
                      ? null
                      : ActiveSound(
                          sound: model,
                          volume: (data['volume'] as num).toDouble(),
                          enabled: data['enabled'] as bool? ?? true,
                        );
                })
                .whereType<ActiveSound>()
                .toList();
            return SavedMix(
              id: map['id'] as String,
              name: map['name'] as String,
              sounds: active,
            );
          })
          .where((mix) => mix.sounds.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMixes(List<SavedMix> mixes) => _preferences.setString(
    'savedMixes',
    jsonEncode(mixes.map((e) => e.toJson()).toList()),
  );
  bool get premium => _preferences.getBool('premium') ?? false;
  Future<void> setPremium(bool value) => _preferences.setBool('premium', value);
}
