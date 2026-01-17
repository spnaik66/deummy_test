import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class CountdownService with ChangeNotifier {
  Timer? _timer;
  Duration _remainingTime = const Duration();
  DateTime _targetDate = DateTime(2025, 11, 01);
  String _storageKey = 'countdown_date';

  Duration get remainingTime => _remainingTime;
  DateTime get targetDate => _targetDate;

  CountdownService() {
    _loadDate();
    _updateRemainingTime();
    _startTimer();
  }

  Future<void> _loadDate() async {
    var prefs = await SharedPreferences.getInstance();
    var dateStr = prefs.getString(_storageKey);
    if (dateStr != null && dateStr.isNotEmpty) {
      try {
        _targetDate = DateTime.parse(dateStr);
      } catch (e) {
        // ignore
      }
    }
    notifyListeners();
  }

  Future<void> setTargetDate(DateTime d) async {
    _targetDate = d;
    var prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, d.toIso8601String());
    _updateRemainingTime();
    notifyListeners();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    final now = DateTime.now();
    if (now.isBefore(_targetDate)) {
      _remainingTime = _targetDate.difference(now);
    } else {
      _remainingTime = const Duration();
    }
    notifyListeners();
  }

  String get formattedTime {
    final days = _remainingTime.inDays;
    final hours = _remainingTime.inHours.remainder(24);
    final minutes = _remainingTime.inMinutes.remainder(60);
    final seconds = _remainingTime.inSeconds.remainder(60);

    return '$days days, $hours hours, $minutes minutes, $seconds seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
} 