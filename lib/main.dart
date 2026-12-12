import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/app/squig_app.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/core/utils/audio_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock to Portrait Mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Enable Immersive Mode
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  // Initialize Audio
  // Assets come from tool/gen_audio.py; a failed preload only costs latency.
  try {
    await AudioService.init();
  } catch (e) {
    debugPrint('Audio preload failed: $e');
  }

  final prefs = await SharedPreferences.getInstance();
  final appState = AppState(prefs);

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const SquigApp(),
    ),
  );
}
