import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MotivationalQuote {
  final String text;
  final String author;
  final bool isCustom;

  MotivationalQuote({
    required this.text,
    required this.author,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'author': author,
    'isCustom': isCustom,
  };

  factory MotivationalQuote.fromJson(Map<String, dynamic> json) => MotivationalQuote(
    text: json['text'],
    author: json['author'],
    isCustom: json['isCustom'] ?? false,
  );
}

class MotivationalService with ChangeNotifier {
  List<MotivationalQuote> _quotes = [];
  MotivationalQuote? _currentQuote;
  static const String _storageKey = 'motivational_quotes';
  static List<MotivationalQuote> _defaultQuotes = [
    MotivationalQuote(
      text: "The only way to do great work is to love what you do.",
      author: "Steve Jobs",
    ),
    MotivationalQuote(
      text: "Don't watch the clock; do what it does. Keep going.",
      author: "Sam Levenson",
    ),
     MotivationalQuote(
      text: "Success is not final, failure is not fatal: it is the courage to continue that counts.",
      author: "Winston Churchill",
    ),
  ];

  MotivationalQuote? get currentQuote => _currentQuote;

  MotivationalService() {
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    final quotesJson = prefs.getStringList(_storageKey);
    
    if (quotesJson == null || quotesJson.isEmpty) {
      _quotes = List.from(_defaultQuotes);
      await _saveQuotes();
    } else {
      _quotes = quotesJson
          .map((json) => MotivationalQuote.fromJson(jsonDecode(json)))
          .toList();
    }
    
    _setRandomQuote();
  }

  Future<void> _saveQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    final quotesJson = _quotes
        .map((quote) => jsonEncode(quote.toJson()))
        .toList();
    await prefs.setStringList(_storageKey, quotesJson);
  }

  void _setRandomQuote() {
    if (_quotes.isNotEmpty) {
      _currentQuote = _quotes[_quotes.length > 1 ? DateTime.now().millisecondsSinceEpoch % _quotes.length : 0];
      notifyListeners();
    }
  }

  Future<void> addCustomQuote(String text, String author) async {
    final newQuote = MotivationalQuote(
      text: text,
      author: author,
      isCustom: true,
    );
    _quotes.add(newQuote);
    await _saveQuotes();
    _currentQuote = newQuote;
    notifyListeners();
  }

  Future<void> removeQuote(MotivationalQuote quote) async {
    if (quote.isCustom) {
      _quotes.removeWhere((q) => q.text == quote.text && q.author == quote.author);
      await _saveQuotes();
      _setRandomQuote();
    }
  }

  void refreshQuote() {
    _setRandomQuote();
  }
} 