import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StatData {
  String date;
  int pomodoros;
  int tasks;
  int timeFocused;

  StatData({required this.date, this.pomodoros = 0, this.tasks = 0, this.timeFocused = 0});

  Map<String, dynamic> toJson() => {
    'date': date,
    'pomodoros': pomodoros,
    'tasks': tasks,
    'timeFocused': timeFocused,
  };

  factory StatData.fromJson(Map<String, dynamic> json) {
    return StatData(
      date: json['date'],
      pomodoros: json['pomodoros'] ?? 0,
      tasks: json['tasks'] ?? 0,
      timeFocused: json['timeFocused'] ?? 0,
    );
  }
}

class StatisticsService with ChangeNotifier {
  List<StatData> _allData = [];
  String _key = 'stats_data';

  StatisticsService() {
    _loadData();
  }

  Future<void> _loadData() async {
    var prefs = await SharedPreferences.getInstance();
    var dataStr = prefs.getStringList(_key);
    if (dataStr != null) {
      for (var x in dataStr) {
        _allData.add(StatData.fromJson(jsonDecode(x)));
      }
    }
    notifyListeners();
  }

  Future<void> _saveData() async {
    var prefs = await SharedPreferences.getInstance();
    var dataStr = <String>[];
    for (var x in _allData) {
      dataStr.add(jsonEncode(x.toJson()));
    }
    await prefs.setStringList(_key, dataStr);
  }

  String _getDateStr(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  void recordPomodoro(int workDur) {
    var now = DateTime.now();
    var dateStr = _getDateStr(now);
    var found = false;
    for (var i = 0; i < _allData.length; i++) {
      if (_allData[i].date == dateStr) {
        _allData[i].pomodoros = _allData[i].pomodoros + 1;
        _allData[i].timeFocused = _allData[i].timeFocused + workDur;
        found = true;
        break;
      }
    }
    if (found == false) {
      _allData.add(StatData(date: dateStr, pomodoros: 1, timeFocused: workDur));
    }
    _saveData();
    notifyListeners();
  }

  void recordTask() {
    var now = DateTime.now();
    var dateStr = _getDateStr(now);
    var found = false;
    for (var i = 0; i < _allData.length; i++) {
      if (_allData[i].date == dateStr) {
        _allData[i].tasks = _allData[i].tasks + 1;
        found = true;
        break;
      }
    }
    if (found == false) {
      _allData.add(StatData(date: dateStr, tasks: 1));
    }
    _saveData();
    notifyListeners();
  }

  Map<String, dynamic> getDailyStats() {
    var now = DateTime.now();
    var dateStr = _getDateStr(now);
    for (var x in _allData) {
      if (x.date == dateStr) {
        return {
          'pomodoros': x.pomodoros,
          'tasks': x.tasks,
          'timeFocused': x.timeFocused,
        };
      }
    }
    return {'pomodoros': 0, 'tasks': 0, 'timeFocused': 0};
  }

  Map<String, dynamic> getWeeklyStats() {
    var now = DateTime.now();
    var pomodoros = 0;
    var tasks = 0;
    var timeFocused = 0;
    for (var i = 0; i < 7; i++) {
      var d = now.subtract(Duration(days: i));
      var dateStr = _getDateStr(d);
      for (var x in _allData) {
        if (x.date == dateStr) {
          pomodoros = pomodoros + x.pomodoros;
          tasks = tasks + x.tasks;
          timeFocused = timeFocused + x.timeFocused;
          break;
        }
      }
    }
    return {'pomodoros': pomodoros, 'tasks': tasks, 'timeFocused': timeFocused};
  }

  Map<String, dynamic> getMonthlyStats() {
    var now = DateTime.now();
    var pomodoros = 0;
    var tasks = 0;
    var timeFocused = 0;
    var currentMonth = now.month;
    var currentYear = now.year;
    for (var x in _allData) {
      var parts = x.date.split('-');
      if (parts.length == 3) {
        var year = int.tryParse(parts[0]);
        var month = int.tryParse(parts[1]);
        if (year == currentYear && month == currentMonth) {
          pomodoros = pomodoros + x.pomodoros;
          tasks = tasks + x.tasks;
          timeFocused = timeFocused + x.timeFocused;
        }
      }
    }
    return {'pomodoros': pomodoros, 'tasks': tasks, 'timeFocused': timeFocused};
  }

  List<Map<String, dynamic>> getDailyDataForWeek() {
    var result = <Map<String, dynamic>>[];
    var now = DateTime.now();
    for (var i = 6; i >= 0; i--) {
      var d = now.subtract(Duration(days: i));
      var dateStr = _getDateStr(d);
      var found = false;
      for (var x in _allData) {
        if (x.date == dateStr) {
          result.add({'date': dateStr, 'pomodoros': x.pomodoros, 'tasks': x.tasks, 'timeFocused': x.timeFocused});
          found = true;
          break;
        }
      }
      if (found == false) {
        result.add({'date': dateStr, 'pomodoros': 0, 'tasks': 0, 'timeFocused': 0});
      }
    }
    return result;
  }

  List<Map<String, dynamic>> getDailyDataForMonth() {
    var result = <Map<String, dynamic>>[];
    var now = DateTime.now();
    var currentMonth = now.month;
    var currentYear = now.year;
    var daysInMonth = DateTime(currentYear, currentMonth + 1, 0).day;
    for (var i = 1; i <= daysInMonth; i++) {
      var d = DateTime(currentYear, currentMonth, i);
      var dateStr = _getDateStr(d);
      var found = false;
      for (var x in _allData) {
        if (x.date == dateStr) {
          result.add({'date': dateStr, 'pomodoros': x.pomodoros, 'tasks': x.tasks, 'timeFocused': x.timeFocused});
          found = true;
          break;
        }
      }
      if (found == false) {
        result.add({'date': dateStr, 'pomodoros': 0, 'tasks': 0, 'timeFocused': 0});
      }
    }
    return result;
  }
}