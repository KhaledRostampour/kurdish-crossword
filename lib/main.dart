import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/audio/audio_service.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light));
  final prefs = await SharedPreferences.getInstance();
  final audio = AudioService();
  // Preload in background; never block first frame on audio.
  audio.init();
  runApp(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      audioProvider.overrideWithValue(audio),
    ],
    child: const PeyvistanApp(),
  ));
}
