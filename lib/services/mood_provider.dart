import 'package:flutter/material.dart';

class MoodProvider extends ChangeNotifier {
  List<String> _moodEntries = [];
  List<String> get moodEntries => List.unmodifiable(_moodEntries);

  void logMood(String mood) {
    _moodEntries.add(mood);
    notifyListeners();
  }

  void clearMoods() {
    _moodEntries.clear();
    notifyListeners();
  }
}
