import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  final SharedPreferences _prefs;

  int _completedLevelsCount = 0;

  AppState(this._prefs) {
    _completedLevelsCount = _prefs.getInt('completedLevelsCount') ?? 0;
  }

  int get completedLevelsCount => _completedLevelsCount;

  void completeLevel(int levelNumber) {
    if (levelNumber > _completedLevelsCount) {
      _completedLevelsCount = levelNumber;
      _prefs.setInt('completedLevelsCount', _completedLevelsCount);
      notifyListeners();
    }
  }

  bool isLevelUnlocked(int levelNumber) {
    return levelNumber <= _completedLevelsCount + 1;
  }

  bool isLevelCompleted(int levelNumber) {
    return levelNumber <= _completedLevelsCount;
  }
}
