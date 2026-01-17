import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PomodoroService with ChangeNotifier {
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isBreak = false;
  int _workDuration = 25 * 60; // 25 minutes in seconds
  int _breakDuration = 5 * 60; // 5 minutes in seconds
  static const String _storageKey = 'pomodoro_settings';

  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isBreak => _isBreak;
  int get workDuration => _workDuration;
  int get breakDuration => _breakDuration;

  PomodoroService() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _workDuration = prefs.getInt('${_storageKey}_work') ?? 25 * 60;
    _breakDuration = prefs.getInt('${_storageKey}_break') ?? 5 * 60;
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('${_storageKey}_work', _workDuration);
    await prefs.setInt('${_storageKey}_break', _breakDuration);
  }

  void setWorkDuration(int minutes) {
    _workDuration = minutes * 60;
    _saveSettings();
    notifyListeners();
  }

  void setBreakDuration(int minutes) {
    _breakDuration = minutes * 60;
    _saveSettings();
    notifyListeners();
  }

  void startTimer() {
    if (!_isRunning) {
      _isRunning = true;
      _remainingSeconds = _isBreak ? _breakDuration : _workDuration;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          notifyListeners();
        } else {
          _timer?.cancel();
          _isRunning = false;
          _isBreak = !_isBreak;
          notifyListeners();
        }
      });
    }
  }

  void pauseTimer() {
    if (_isRunning) {
      _timer?.cancel();
      _isRunning = false;
      notifyListeners();
    }
  }

  void resetTimer() {
    _timer?.cancel();
    _isRunning = false;
    _remainingSeconds = _isBreak ? _breakDuration : _workDuration;
    notifyListeners();
  }

  void toggleBreak() {
    _isBreak = !_isBreak;
    _remainingSeconds = _isBreak ? _breakDuration : _workDuration;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
} 