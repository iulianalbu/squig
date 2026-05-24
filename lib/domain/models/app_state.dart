import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  final SharedPreferences _prefs;

  double _backgroundSpeed = 1.0;
  int _completedLevelsCount = 0;

  AppState(this._prefs) {
    _backgroundSpeed = _prefs.getDouble('backgroundSpeed') ?? 1.0;
    _completedLevelsCount = _prefs.getInt('completedLevelsCount') ?? 0;
  }

  double get backgroundSpeed => _backgroundSpeed;
  int get completedLevelsCount => _completedLevelsCount;

  set backgroundSpeed(double value) {
    _backgroundSpeed = value;
    _prefs.setDouble('backgroundSpeed', value);
    notifyListeners();
  }

  void completeLevel(String id) {
    // Basic progression logic
    final completed = _prefs.getStringList('completedLevels') ?? [];
    if (!completed.contains(id)) {
      completed.add(id);
      _prefs.setStringList('completedLevels', completed);
      _completedLevelsCount = completed.length;
      notifyListeners();
    }
  }

  bool isLevelCompleted(String id) {
    final completed = _prefs.getStringList('completedLevels') ?? [];
    return completed.contains(id);
  }
}
