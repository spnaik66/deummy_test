import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppController {
  late SharedPreferences _prefs;
  final ValueNotifier<int> workDuration = ValueNotifier(25); // in minutes
  final ValueNotifier<int> breakDuration = ValueNotifier(5); // in minutes
  final ValueNotifier<bool> isRunning = ValueNotifier(false);
  final ValueNotifier<int> elapsedSeconds = ValueNotifier(0); // Reverse timer
  Timer? _timer;

  void startTimer() {
    if (isRunning.value) return;
    isRunning.value = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      elapsedSeconds.value++; // Increment elapsed seconds
    });
  }

  void pauseTimer() {
    isRunning.value = false;
    _timer?.cancel();
  }

  void resetTimer() {
    isRunning.value = false;
    _timer?.cancel();
    elapsedSeconds.value = 0; // Reset elapsed seconds
  }
}