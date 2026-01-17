import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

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
  });

  Map<String, dynamic> toJson() {
    var x = {
      'id': id,
      'title': title,
      'description': description,
      'isImportant': isImportant,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
    if (dueDate != null) {
      x['dueDate'] = dueDate!.toIso8601String();
    }
    x['category'] = category;
    x['priority'] = priority;
    x['subtasks'] = subtasks;
    x['subtaskCompleted'] = subtaskCompleted;
    return x;
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    var t = Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isImportant: json['isImportant'],
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
    );
    if (json['dueDate'] != null) {
      t.dueDate = DateTime.parse(json['dueDate']);
    }
    if (json['category'] != null) {
      t.category = json['category'];
    }
    if (json['priority'] != null) {
      t.priority = json['priority'];
    }
    if (json['subtasks'] != null) {
      t.subtasks = List<String>.from(json['subtasks']);
    }
    if (json['subtaskCompleted'] != null) {
      t.subtaskCompleted = List<bool>.from(json['subtaskCompleted']);
    }
    return t;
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
    var index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      var oldTask = _tasks[index];
      _tasks[index] = Task(
        id: oldTask.id,
        title: oldTask.title,
        description: oldTask.description,
        isImportant: oldTask.isImportant,
        isCompleted: !oldTask.isCompleted,
        createdAt: oldTask.createdAt,
        dueDate: oldTask.dueDate,
        category: oldTask.category,
        priority: oldTask.priority,
        subtasks: oldTask.subtasks,
        subtaskCompleted: oldTask.subtaskCompleted,
      );
      await _saveTasks();
      notifyListeners();
    }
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
} 