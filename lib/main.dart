import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squig/app/squig_app.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/core/utils/audio_service.dart';
import 'package:squig/core/utils/haptics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock to Portrait Mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Audio
  // Assets come from tool/gen_audio.py; a failed preload only costs latency.
  try {
    await AudioService.init();
  } catch (e) {
    debugPrint('Audio preload failed: $e');
  }

  final prefs = await SharedPreferences.getInstance();
  final appState = AppState(prefs);

  // Push settings into the services that read them, now and on every change.
  void applySettings() {
    AudioService.sfxEnabled = appState.setting(Setting.soundEffects);
    AudioService.musicEnabled = appState.setting(Setting.ambientMusic);
    Haptics.tactile = appState.setting(Setting.tactileFeedback);
    Haptics.success = appState.setting(Setting.successVibration);
    SystemChrome.setEnabledSystemUIMode(appState.setting(Setting.immersiveMode)
        ? SystemUiMode.immersiveSticky
        : SystemUiMode.edgeToEdge);
  }

  applySettings();
  appState.addListener(applySettings);

  // Silence the drone while the app is backgrounded; registers itself with the binding.
  AppLifecycleListener(onHide: AudioService.pauseAmbient, onShow: AudioService.resumeAmbient);

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const SquigApp(),
    ),
  );
}
