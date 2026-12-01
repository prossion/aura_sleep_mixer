import 'package:flutter/cupertino.dart';

enum SoundCategory { water, weather, nature, urban, noise, relax }

class SoundModel {
  const SoundModel({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.assetPath,
    required this.colors,
  });
  final String id, name, assetPath;
  final SoundCategory category;
  final IconData icon;
  final List<Color> colors;
}

class ActiveSound {
  const ActiveSound({
    required this.sound,
    this.volume = .7,
    this.enabled = true,
  });
  final SoundModel sound;
  final double volume;
  final bool enabled;
  ActiveSound copyWith({double? volume, bool? enabled}) => ActiveSound(
    sound: sound,
    volume: volume ?? this.volume,
    enabled: enabled ?? this.enabled,
  );
  Map<String, dynamic> toJson() => {
    'id': sound.id,
    'volume': volume,
    'enabled': enabled,
  };
}

class SavedMix {
  const SavedMix({required this.id, required this.name, required this.sounds});
  final String id, name;
  final List<ActiveSound> sounds;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sounds': sounds.map((e) => e.toJson()).toList(),
  };
}

const sounds = <SoundModel>[
  SoundModel(
    id: 'rain',
    name: 'Rain',
    category: SoundCategory.water,
    icon: CupertinoIcons.cloud_rain_fill,
    assetPath:
        'assets/audio/864683__kkenny101__loopable-filtered-rain-resonance-drone.wav',
    colors: [Color(0xFF315B8A), Color(0xFF172D52)],
  ),
  SoundModel(
    id: 'ocean',
    name: 'Ocean',
    category: SoundCategory.water,
    icon: CupertinoIcons.waveform,
    assetPath: 'assets/audio/852826__kkenny101__gentle-ocean-waves-loop.wav',
    colors: [Color(0xFF1976A3), Color(0xFF153458)],
  ),
  SoundModel(
    id: 'wind',
    name: 'Wind',
    category: SoundCategory.weather,
    icon: CupertinoIcons.wind,
    assetPath: 'assets/audio/wind.wav',
    colors: [Color(0xFF668399), Color(0xFF253448)],
  ),
  SoundModel(
    id: 'forest',
    name: 'Forest',
    category: SoundCategory.nature,
    icon: CupertinoIcons.tree,
    assetPath: 'assets/audio/forest.wav',
    colors: [Color(0xFF28745D), Color(0xFF173D38)],
  ),
  SoundModel(
    id: 'city',
    name: 'City',
    category: SoundCategory.urban,
    icon: CupertinoIcons.building_2_fill,
    assetPath:
        'assets/audio/827412__kvv_audio__amburbn_night-city-insects-01_kvv-audio_free.wav',
    colors: [Color(0xFF6D5B8C), Color(0xFF302747)],
  ),
  SoundModel(
    id: 'cafe',
    name: 'Café',
    category: SoundCategory.urban,
    icon: CupertinoIcons.circle_grid_hex_fill,
    assetPath: 'assets/audio/99632__tomlija__small-cafe-ambience.wav',
    colors: [Color(0xFF956843), Color(0xFF472E25)],
  ),
  SoundModel(
    id: 'fan',
    name: 'Fan',
    category: SoundCategory.noise,
    icon: CupertinoIcons.circle_grid_3x3_fill,
    assetPath: 'assets/audio/fan.wav',
    colors: [Color(0xFF56758C), Color(0xFF263B50)],
  ),
  SoundModel(
    id: 'white_noise',
    name: 'White Noise',
    category: SoundCategory.noise,
    icon: CupertinoIcons.waveform_path,
    assetPath: 'assets/audio/white_noise.wav',
    colors: [Color(0xFF66728A), Color(0xFF30394D)],
  ),
  SoundModel(
    id: 'nature',
    name: 'Nature',
    category: SoundCategory.nature,
    icon: CupertinoIcons.leaf_arrow_circlepath,
    assetPath: 'assets/audio/nature.wav',
    colors: [Color(0xFF488F58), Color(0xFF20482D)],
  ),
  SoundModel(
    id: 'asmr',
    name: 'ASMR',
    category: SoundCategory.relax,
    icon: CupertinoIcons.ear,
    assetPath: 'assets/audio/asmr.wav',
    colors: [Color(0xFF9060A8), Color(0xFF42284F)],
  ),
  SoundModel(
    id: 'fire',
    name: 'Fire',
    category: SoundCategory.relax,
    icon: CupertinoIcons.flame_fill,
    assetPath: 'assets/audio/fire.wav',
    colors: [Color(0xFFB75C39), Color(0xFF54281E)],
  ),
  SoundModel(
    id: 'space',
    name: 'Space',
    category: SoundCategory.relax,
    icon: CupertinoIcons.sparkles,
    assetPath: 'assets/audio/space.wav',
    colors: [Color(0xFF5149A3), Color(0xFF24244F)],
  ),
  SoundModel(
    id: 'thunder',
    name: 'Thunder',
    category: SoundCategory.weather,
    icon: CupertinoIcons.cloud_bolt_rain_fill,
    assetPath:
        'assets/audio/467438__carthny__birds-after-the-storm-distant-thunder.mp3',
    colors: [Color(0xFF4E5989), Color(0xFF222944)],
  ),
];
SoundModel? soundById(String id) {
  for (final sound in sounds) {
    if (sound.id == id) return sound;
  }
  return null;
}
