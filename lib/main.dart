import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/app.dart';
import 'core/audio/audio_mixer_service.dart';
import 'core/storage/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LocalStore(await SharedPreferences.getInstance());
  final audio = JustAudioMixerService();
  await audio.configure();
  runApp(AuraApp(store: store, audio: audio));
}
