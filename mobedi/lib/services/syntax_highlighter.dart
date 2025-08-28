import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/syntax_config.dart';

class SyntaxHighlighter {
  static final Map<String, SyntaxConfig> _configs = {};
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    
    // Load default syntax configurations
    await _loadConfig('kotlin');
    await _loadConfig('java');
    await _loadConfig('python');
    
    _initialized = true;
  }

  static Future<void> _loadConfig(String language) async {
    try {
      final configString = await rootBundle.loadString('assets/syntax_configs/$language.json');
      final configJson = json.decode(configString);
      _configs[language] = SyntaxConfig.fromJson(configJson);
    } catch (e) {
      print('Error loading syntax config for $language: $e');
    }
  }

  static SyntaxConfig? getConfig(String language) {
    return _configs[language.toLowerCase()];
  }

  static String getLanguageFromExtension(String extension) {
    switch (extension.toLowerCase()) {
      case '.kt':
        return 'kotlin';
      case '.java':
        return 'java';
      case '.py':
        return 'python';
      default:
        return 'text';
    }
  }

  static Map<String, TextStyle> getHighlightTheme() {
    return {
      'keyword': const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
      'string': const TextStyle(color: Colors.green),
      'comment': const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      'type': const TextStyle(color: Colors.purple),
      'number': const TextStyle(color: Colors.orange),
      'default': const TextStyle(color: Colors.black),
    };
  }
}