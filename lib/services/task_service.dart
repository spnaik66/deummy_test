import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/time_log.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final bool isImportant;
  final bool isCompleted;
  final DateTime createdAt;
  DateTime? dueDate;
  String category;
  int priority;
  List<String> subtasks;
  List<bool> subtaskCompleted;
  
  // Time tracking fields
  final int totalTimeSpent; // in seconds
  final bool isBillable;
  final double? hourlyRate;
  final List<TimeLog> timeLogs;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isImportant,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.category = 'none',
    this.priority = 0,
    this.subtasks = const [],
    this.subtaskCompleted = const [],
    this.totalTimeSpent = 0,
    this.isBillable = false,
    this.hourlyRate,
    this.timeLogs = const [],
  });

  /// Get total billable amount for this task
  double get totalBillableAmount {
    if (!isBillable || hourlyRate == null) return 0.0;
    return timeLogs
        .where((log) => log.isBillable)
        .fold(0.0, (sum, log) => sum + log.billableAmount);
  }

  /// Get formatted time spent string (e.g., "2h 30m")
  String get formattedTimeSpent {
    final hours = totalTimeSpent ~/ 3600;
    final minutes = (totalTimeSpent % 3600) ~/ 60;
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else if (minutes > 0) {
      return '${minutes}m';
    }
    return '0m';
  }

  /// Create a copy with updated fields
  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isImportant,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    String? category,
    int? priority,
    List<String>? subtasks,
    List<bool>? subtaskCompleted,
    int? totalTimeSpent,
    bool? isBillable,
    double? hourlyRate,
    List<TimeLog>? timeLogs,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      subtasks: subtasks ?? this.subtasks,
      subtaskCompleted: subtaskCompleted ?? this.subtaskCompleted,
      totalTimeSpent: totalTimeSpent ?? this.totalTimeSpent,
      isBillable: isBillable ?? this.isBillable,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      timeLogs: timeLogs ?? this.timeLogs,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'isImportant': isImportant,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'category': category,
      'priority': priority,
      'subtasks': subtasks,
      'subtaskCompleted': subtaskCompleted,
      'totalTimeSpent': totalTimeSpent,
      'isBillable': isBillable,
      'timeLogs': timeLogs.map((log) => log.toJson()).toList(),
    };
    
    if (dueDate != null) {
      json['dueDate'] = dueDate!.toIso8601String();
    }
    if (hourlyRate != null) {
      json['hourlyRate'] = hourlyRate;
    }
    
    return json;
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    final task = Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      isImportant: json['isImportant'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueDate: json['dueDate'] != null 
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      category: json['category'] as String? ?? 'none',
      priority: json['priority'] as int? ?? 0,
      subtasks: json['subtasks'] != null 
          ? List<String>.from(json['subtasks'] as List)
          : const [],
      subtaskCompleted: json['subtaskCompleted'] != null
          ? List<bool>.from(json['subtaskCompleted'] as List)
          : const [],
      totalTimeSpent: json['totalTimeSpent'] as int? ?? 0,
      isBillable: json['isBillable'] as bool? ?? false,
      hourlyRate: json['hourlyRate'] != null 
          ? (json['hourlyRate'] as num).toDouble()
          : null,
      timeLogs: json['timeLogs'] != null
          ? (json['timeLogs'] as List)
              .map((log) => TimeLog.fromJson(log as Map<String, dynamic>))
              .toList()
          : const [],
    );
    return task;
  }
}

class TaskService with ChangeNotifier {
  List<Task> _tasks = [];
  String _storageKey = 'tasks';
  String searchQuery = '';
  String sortBy = 'date';
  String filterCategory = 'all';
  int filterPriority = -1;

  List<Task> get tasks {
    var result = List<Task>.from(_tasks);
    if (searchQuery.isNotEmpty) {
      result = result.where((t) {
        return t.title.toLowerCase().contains(searchQuery.toLowerCase()) || 
               t.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
               t.category.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();
    }
    if (filterCategory != 'all') {
      result = result.where((t) => t.category == filterCategory).toList();
    }
    if (filterPriority != -1) {
      result = result.where((t) => t.priority == filterPriority).toList();
    }
    if (sortBy == 'date') {
      result.sort((a, b) {
        if (a.dueDate != null && b.dueDate != null) {
          return a.dueDate!.compareTo(b.dueDate!);
        }
        if (a.dueDate != null) return -1;
        if (b.dueDate != null) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    } else if (sortBy == 'priority') {
      result.sort((a, b) => b.priority.compareTo(a.priority));
    } else if (sortBy == 'name') {
      result.sort((a, b) => a.title.compareTo(b.title));
    }
    return result;
  }

  List<Task> get importantTasks {
    return _tasks.where((task) => task.isImportant).toList();
  }

  List<String> get categories {
    var cats = <String>[];
    for (var t in _tasks) {
      if (t.category.isNotEmpty && t.category != 'none' && !cats.contains(t.category)) {
        cats.add(t.category);
      }
    }
    return cats;
  }

  TaskService() {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    var prefs = await SharedPreferences.getInstance();
    var tasksJson = prefs.getStringList(_storageKey) ?? [];
    _tasks = tasksJson.map((json) => Task.fromJson(jsonDecode(json))).toList();
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    var prefs = await SharedPreferences.getInstance();
    var tasksJson = _tasks.map((task) => jsonEncode(task.toJson())).toList();
    await prefs.setStringList(_storageKey, tasksJson);
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> updateTask(Task updatedTask) async {
    var index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      await _saveTasks();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;

    _tasks[index] = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
    );
    
    await _saveTasks();
    notifyListeners();
  }

  void setSearchQuery(String q) {
    searchQuery = q;
    notifyListeners();
  }

  void setSortBy(String s) {
    sortBy = s;
    notifyListeners();
  }

  void setFilterCategory(String c) {
    filterCategory = c;
    notifyListeners();
  }

  void setFilterPriority(int p) {
    filterPriority = p;
    notifyListeners();
  }

  Future<void> addSubtask(String taskId, String subtaskText) async {
    var index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      var task = _tasks[index];
      var newSubtasks = List<String>.from(task.subtasks);
      var newCompleted = List<bool>.from(task.subtaskCompleted);
      newSubtasks.add(subtaskText);
      newCompleted.add(false);
      _tasks[index] = Task(
        id: task.id,
        title: task.title,
        description: task.description,
        isImportant: task.isImportant,
        isCompleted: task.isCompleted,
        createdAt: task.createdAt,
        dueDate: task.dueDate,
        category: task.category,
        priority: task.priority,
        subtasks: newSubtasks,
        subtaskCompleted: newCompleted,
      );
      await _saveTasks();
      notifyListeners();
    }
  }

  Future<void> toggleSubtask(String taskId, int subtaskIndex) async {
    var index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      var task = _tasks[index];
      if (subtaskIndex >= 0 && subtaskIndex < task.subtaskCompleted.length) {
        var newCompleted = List<bool>.from(task.subtaskCompleted);
        newCompleted[subtaskIndex] = !newCompleted[subtaskIndex];
        _tasks[index] = Task(
          id: task.id,
          title: task.title,
          description: task.description,
          isImportant: task.isImportant,
          isCompleted: task.isCompleted,
          createdAt: task.createdAt,
          dueDate: task.dueDate,
          category: task.category,
          priority: task.priority,
          subtasks: task.subtasks,
          subtaskCompleted: newCompleted,
        );
        await _saveTasks();
        notifyListeners();
      }
    }
  }

  Future<void> deleteSubtask(String taskId, int subtaskIndex) async {
    var index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      var task = _tasks[index];
      if (subtaskIndex >= 0 && subtaskIndex < task.subtasks.length) {
        var newSubtasks = List<String>.from(task.subtasks);
        var newCompleted = List<bool>.from(task.subtaskCompleted);
        newSubtasks.removeAt(subtaskIndex);
        newCompleted.removeAt(subtaskIndex);
        _tasks[index] = Task(
          id: task.id,
          title: task.title,
          description: task.description,
          isImportant: task.isImportant,
          isCompleted: task.isCompleted,
          createdAt: task.createdAt,
          dueDate: task.dueDate,
          category: task.category,
          priority: task.priority,
          subtasks: newSubtasks,
          subtaskCompleted: newCompleted,
        );
        await _saveTasks();
        notifyListeners();
      }
    }
  }

  /// Add a manual time entry to a task
  Future<void> addTimeLog(
    String taskId,
    int durationSeconds, {
    String? notes,
    bool isBillable = false,
    double? hourlyRate,
  }) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = _tasks[taskIndex];
    final timeLog = TimeLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      taskId: taskId,
      startTime: DateTime.now().subtract(Duration(seconds: durationSeconds)),
      endTime: DateTime.now(),
      durationSeconds: durationSeconds,
      notes: notes,
      isBillable: isBillable || task.isBillable,
      hourlyRate: hourlyRate ?? task.hourlyRate,
    );

    final updatedLogs = List<TimeLog>.from(task.timeLogs)..add(timeLog);
    final newTotalTime = task.totalTimeSpent + durationSeconds;

    _tasks[taskIndex] = task.copyWith(
      timeLogs: updatedLogs,
      totalTimeSpent: newTotalTime,
    );

    await _saveTasks();
    notifyListeners();
  }

  /// Set billable status and hourly rate for a task
  Future<void> setTaskBillable(
    String taskId,
    bool isBillable,
    double? hourlyRate,
  ) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    _tasks[taskIndex] = _tasks[taskIndex].copyWith(
      isBillable: isBillable,
      hourlyRate: hourlyRate,
    );

    await _saveTasks();
    notifyListeners();
  }

  /// Get total billable amount across all billable tasks
  double getTotalBillableAmount() {
    return _tasks
        .where((task) => task.isBillable)
        .fold(0.0, (sum, task) => sum + task.totalBillableAmount);
  }

  /// Get total time spent across all tasks
  int getTotalTimeSpent() {
    return _tasks.fold(0, (sum, task) => sum + task.totalTimeSpent);
  }

  /// Remove a time log entry
  Future<void> removeTimeLog(String taskId, String logId) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = _tasks[taskIndex];
    final logToRemove = task.timeLogs.firstWhere(
      (log) => log.id == logId,
      orElse: () => throw StateError('Time log not found'),
    );

    final updatedLogs = task.timeLogs.where((log) => log.id != logId).toList();
    final newTotalTime = task.totalTimeSpent - logToRemove.durationSeconds;

    _tasks[taskIndex] = task.copyWith(
      timeLogs: updatedLogs,
      totalTimeSpent: newTotalTime < 0 ? 0 : newTotalTime,
    );

    await _saveTasks();
    notifyListeners();
  }
} 