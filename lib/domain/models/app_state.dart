import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LevelResult {
  final int bestMoves;
  final int stars;

  LevelResult({required this.bestMoves, required this.stars});

  Map<String, dynamic> toJson() => {'bestMoves': bestMoves, 'stars': stars};
  factory LevelResult.fromJson(Map<String, dynamic> json) => 
      LevelResult(bestMoves: json['bestMoves'], stars: json['stars']);
}

enum Setting {
  soundEffects,
  ambientMusic,
  tactileFeedback,
  successVibration,
  showHints,
  immersiveMode,
}

class AppState extends ChangeNotifier {
  final SharedPreferences _prefs;

  int _completedLevelsCount = 0;
  final Map<int, LevelResult> _levelResults = {};

  AppState(this._prefs) {
    _completedLevelsCount = _prefs.getInt('completedLevelsCount') ?? 0;
    
    final resultsJson = _prefs.getString('levelResults');
    if (resultsJson != null) {
      final Map<String, dynamic> decoded = jsonDecode(resultsJson);
      decoded.forEach((key, value) {
        _levelResults[int.parse(key)] = LevelResult.fromJson(value);
      });
    }
  }

  int get completedLevelsCount => _completedLevelsCount;

  LevelResult? getResult(int levelNumber) => _levelResults[levelNumber];

  void completeLevel(int levelNumber, int moves, int stars) {
    // Progression
    if (levelNumber > _completedLevelsCount) {
      _completedLevelsCount = levelNumber;
      _prefs.setInt('completedLevelsCount', _completedLevelsCount);
    }

    // High score & stars
    final existing = _levelResults[levelNumber];
    if (existing == null || stars > existing.stars || (stars == existing.stars && moves < existing.bestMoves)) {
      _levelResults[levelNumber] = LevelResult(
        bestMoves: existing == null ? moves : (moves < existing.bestMoves ? moves : existing.bestMoves),
        stars: existing == null ? stars : (stars > existing.stars ? stars : existing.stars),
      );
      _saveResults();
    }
    
    notifyListeners();
  }

  void _saveResults() {
    final Map<String, dynamic> toEncode = {};
    _levelResults.forEach((key, value) {
      toEncode[key.toString()] = value.toJson();
    });
    _prefs.setString('levelResults', jsonEncode(toEncode));
  }

  /// Every setting defaults to on.
  bool setting(Setting s) => _prefs.getBool('setting.${s.name}') ?? true;

  void setSetting(Setting s, bool value) {
    _prefs.setBool('setting.${s.name}', value);
    notifyListeners();
  }

  /// Clears level progress and results; settings are kept.
  void resetProgress() {
    _completedLevelsCount = 0;
    _levelResults.clear();
    _prefs.remove('completedLevelsCount');
    _prefs.remove('levelResults');
    notifyListeners();
  }

  bool isLevelUnlocked(int levelNumber) {
    return levelNumber <= _completedLevelsCount + 1;
  }

  bool isLevelCompleted(int levelNumber) {
    return levelNumber <= _completedLevelsCount;
  }
}
