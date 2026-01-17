import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StickyNote {
  final String id;
  final String content;
  final String color;
  final DateTime createdAt;

  StickyNote({
    required this.id,
    required this.content,
    required this.color,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'color': color,
    'createdAt': createdAt.toIso8601String(),
  };

  factory StickyNote.fromJson(Map<String, dynamic> json) => StickyNote(
    id: json['id'],
    content: json['content'],
    color: json['color'],
    createdAt: DateTime.parse(json['createdAt']),
  );
}

class StickyNoteService with ChangeNotifier {
  List<StickyNote> _notes = [];
  static const String _storageKey = 'sticky_notes';
  static const List<String> _defaultColors = [
    '#FFE4E1', // Misty Rose
    '#E6E6FA', // Lavender
    '#F0FFF0', // Honeydew
    '#F5F5DC', // Beige
    '#FFF0F5', // Lavender Blush
  ];

  List<StickyNote> get notes => _notes;

  StickyNoteService() {
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getStringList(_storageKey) ?? [];
    _notes = notesJson
        .map((json) => StickyNote.fromJson(jsonDecode(json)))
        .toList();
    notifyListeners();
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = _notes
        .map((note) => jsonEncode(note.toJson()))
        .toList();
    await prefs.setStringList(_storageKey, notesJson);
  }

  Future<void> addNote(String content) async {
    final note = StickyNote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      color: _defaultColors[_notes.length % _defaultColors.length],
      createdAt: DateTime.now(),
    );
    _notes.add(note);
    await _saveNotes();
    notifyListeners();
  }

  Future<void> updateNote(StickyNote updatedNote) async {
    final index = _notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      _notes[index] = updatedNote;
      await _saveNotes();
      notifyListeners();
    }
  }

  Future<void> deleteNote(String noteId) async {
    _notes.removeWhere((note) => note.id == noteId);
    await _saveNotes();
    notifyListeners();
  }
} 