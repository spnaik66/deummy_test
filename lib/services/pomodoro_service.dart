import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PomodoroService with ChangeNotifier {
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isBreak = false;
  int _workDuration = 25 * 60;
  int _breakDuration = 5 * 60;
  int _completedCount = 0;
  bool _autoStart = false;
  int _longBreakAfter = 4;
  int _longBreakDuration = 15 * 60;
  int _currentSessionCount = 0;
  bool _nextBreakIsLong = false;
  static String _storageKey = 'pomodoro_settings';

  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isBreak => _isBreak;
  int get workDuration => _workDuration;
  int get breakDuration => _breakDuration;
  int get completedCount => _completedCount;
  bool get autoStart => _autoStart;
  int get longBreakAfter => _longBreakAfter;
  int get longBreakDuration => _longBreakDuration;
  int get currentSessionCount => _currentSessionCount;
  
  double get progress {
    if (_isBreak) {
      var total = _currentSessionCount >= _longBreakAfter ? _longBreakDuration : _breakDuration;
      if (total == 0) return 0.0;
      return 1.0 - (_remainingSeconds / total);
    } else {
      if (_workDuration == 0) return 0.0;
      return 1.0 - (_remainingSeconds / _workDuration);
    }
  }

  PomodoroService() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    var prefs = await SharedPreferences.getInstance();
    _workDuration = prefs.getInt('${_storageKey}_work') ?? 25 * 60;
    _breakDuration = prefs.getInt('${_storageKey}_break') ?? 5 * 60;
    _completedCount = prefs.getInt('${_storageKey}_completed') ?? 0;
    _autoStart = prefs.getBool('${_storageKey}_autostart') ?? false;
    _longBreakAfter = prefs.getInt('${_storageKey}_longbreakafter') ?? 4;
    _longBreakDuration = prefs.getInt('${_storageKey}_longbreakdur') ?? 15 * 60;
    _currentSessionCount = prefs.getInt('${_storageKey}_sessioncount') ?? 0;
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    var prefs = await SharedPreferences.getInstance();
    await prefs.setInt('${_storageKey}_work', _workDuration);
    await prefs.setInt('${_storageKey}_break', _breakDuration);
    await prefs.setInt('${_storageKey}_completed', _completedCount);
    await prefs.setBool('${_storageKey}_autostart', _autoStart);
    await prefs.setInt('${_storageKey}_longbreakafter', _longBreakAfter);
    await prefs.setInt('${_storageKey}_longbreakdur', _longBreakDuration);
    await prefs.setInt('${_storageKey}_sessioncount', _currentSessionCount);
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
    if (_isRunning == false) {
      _isRunning = true;
      if (_isBreak == true) {
        if (_nextBreakIsLong == true) {
          _remainingSeconds = _longBreakDuration;
          _nextBreakIsLong = false;
        } else {
          _remainingSeconds = _breakDuration;
        }
      } else {
        _remainingSeconds = _workDuration;
      }
      _timer = Timer.periodic(Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          _remainingSeconds = _remainingSeconds - 1;
          notifyListeners();
        } else {
          _timer?.cancel();
          _isRunning = false;
          if (_isBreak == false) {
            _completedCount = _completedCount + 1;
            _currentSessionCount = _currentSessionCount + 1;
            if (_currentSessionCount >= _longBreakAfter) {
              _nextBreakIsLong = true;
              _currentSessionCount = 0;
            }
            _saveSettings();
          }
          _isBreak = !_isBreak;
          if (_autoStart == true) {
            Future.delayed(Duration(milliseconds: 500), () {
              if (_isRunning == false) {
                startTimer();
              }
            });
          }
          notifyListeners();
        }
      });
    }
  }

  void pauseTimer() {
    if (_isRunning == true) {
      _timer?.cancel();
      _isRunning = false;
      notifyListeners();
    }
  }

  void resetTimer() {
    _timer?.cancel();
    _isRunning = false;
    if (_isBreak == true) {
      if (_nextBreakIsLong == true) {
        _remainingSeconds = _longBreakDuration;
      } else {
        _remainingSeconds = _breakDuration;
      }
    } else {
      _remainingSeconds = _workDuration;
    }
    notifyListeners();
  }

  void toggleBreak() {
    _isBreak = !_isBreak;
    if (_isBreak == true) {
      if (_nextBreakIsLong == true) {
        _remainingSeconds = _longBreakDuration;
        _nextBreakIsLong = false;
      } else {
        _remainingSeconds = _breakDuration;
      }
    } else {
      _remainingSeconds = _workDuration;
    }
    notifyListeners();
  }

  void setAutoStart(bool val) {
    _autoStart = val;
    _saveSettings();
    notifyListeners();
  }

  void setLongBreakAfter(int num) {
    if (num > 0 && num < 20) {
      _longBreakAfter = num;
      _saveSettings();
      notifyListeners();
    }
  }

  void setLongBreakDuration(int mins) {
    if (mins > 0 && mins < 120) {
      _longBreakDuration = mins * 60;
      _saveSettings();
      notifyListeners();
    }
  }

  void resetCounter() {
    _completedCount = 0;
    _currentSessionCount = 0;
    _nextBreakIsLong = false;
    _saveSettings();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
} 