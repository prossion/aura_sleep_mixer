import 'package:aura_sleep_mixer/core/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog contains thirteen unique sounds', () {
    expect(sounds, hasLength(13));
    expect(sounds.map((sound) => sound.id).toSet(), hasLength(13));
  });

  test('active sound preserves independent volume', () {
    final active = ActiveSound(sound: sounds.first, volume: .8);
    expect(active.copyWith(volume: .3).volume, .3);
    expect(active.volume, .8);
  });
}
