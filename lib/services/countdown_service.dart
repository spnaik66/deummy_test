import 'package:flutter/foundation.dart';
import 'dart:async';

class CountdownService with ChangeNotifier {
  Timer? _timer;
  Duration _remainingTime = const Duration();
  final DateTime _targetDate = DateTime(2025, 11, 01);

  Duration get remainingTime => _remainingTime;

  CountdownService() {
    _updateRemainingTime();
    _startTimer();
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