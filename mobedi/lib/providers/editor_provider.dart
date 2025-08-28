import 'package:flutter/material.dart';
import '../models/file_model.dart';
import '../services/file_service.dart';
import '../services/compilation_service.dart';

class EditorProvider with ChangeNotifier {
  final FileService _fileService = FileService();
  final CompilationService _compilationService = CompilationService();
  
  FileModel? _currentFile;
  String _searchQuery = '';
  String _replaceText = '';
  bool _caseSensitive = false;
  bool _wholeWord = false;
  int _wordCount = 0;
  int _charCount = 0;
  List<String> _undoStack = [];
  List<String> _redoStack = [];
  bool _isCompiling = false;

  // Getters
  FileModel? get currentFile => _currentFile;
  String get searchQuery => _searchQuery;
  String get replaceText => _replaceText;
  bool get caseSensitive => _caseSensitive;
  bool get wholeWord => _wholeWord;
  int get wordCount => _wordCount;
  int get charCount => _charCount;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;
  bool get isCompiling => _isCompiling;

  // File Operations
  Future<void> createNewFile(String name, String extension) async {
    _currentFile = await _fileService.createNewFile(name, extension);
    _resetEditor();
    notifyListeners();
  }

  Future<void> openFile(String path) async {
    _currentFile = await _fileService.openFile(path);
    _resetEditor();
    _updateCounts();
    notifyListeners();
  }

  Future<void> saveCurrentFile() async {
    if (_currentFile != null) {
      await _fileService.saveFile(_currentFile!);
      notifyListeners();
    }
  }

  // Text Operations
  void updateContent(String content) {
    if (_currentFile != null) {
      _addToUndoStack(_currentFile!.content);
      _currentFile!.content = content;
      _currentFile!.isModified = true;
      _updateCounts();
      notifyListeners();
      
      // Auto-save after 5 seconds of inactivity
      _scheduleAutoSave();
    }
  }

  void undo() {
    if (_undoStack.isNotEmpty && _currentFile != null) {
      _redoStack.add(_currentFile!.content);
      _currentFile!.content = _undoStack.removeLast();
      _currentFile!.isModified = true;
      _updateCounts();
      notifyListeners();
    }
  }

  void redo() {
    if (_redoStack.isNotEmpty && _currentFile != null) {
      _addToUndoStack(_currentFile!.content);
      _currentFile!.content = _redoStack.removeLast();
      _currentFile!.isModified = true;
      _updateCounts();
      notifyListeners();
    }
  }

  // Search & Replace
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setReplaceText(String text) {
    _replaceText = text;
    notifyListeners();
  }

  void toggleCaseSensitive() {
    _caseSensitive = !_caseSensitive;
    notifyListeners();
  }

  void toggleWholeWord() {
    _wholeWord = !_wholeWord;
    notifyListeners();
  }

  List<TextSelection> findMatches(String text) {
    if (_searchQuery.isEmpty || _currentFile == null) return [];
    
    final content = _currentFile!.content;
    final query = _caseSensitive ? _searchQuery : _searchQuery.toLowerCase();
    final searchIn = _caseSensitive ? content : content.toLowerCase();
    
    final matches = <TextSelection>[];
    int startIndex = 0;
    
    while (startIndex < searchIn.length) {
      final index = searchIn.indexOf(query, startIndex);
      if (index == -1) break;
      
      if (_wholeWord && !_isWholeWord(content, index, query.length)) {
        startIndex = index + 1;
        continue;
      }
      
      matches.add(TextSelection(
        baseOffset: index,
        extentOffset: index + query.length,
      ));
      startIndex = index + 1;
    }
    
    return matches;
  }

  void replaceAll() {
    if (_currentFile == null || _searchQuery.isEmpty) return;
    
    _addToUndoStack(_currentFile!.content);
    final content = _currentFile!.content;
    String newContent;
    
    if (_caseSensitive) {
      newContent = content.replaceAll(_searchQuery, _replaceText);
    } else {
      newContent = content.replaceAllMapped(
        RegExp(_searchQuery, caseSensitive: false),
        (match) => _replaceText,
      );
    }
    
    _currentFile!.content = newContent;
    _currentFile!.isModified = true;
    _updateCounts();
    notifyListeners();
  }

  // Compilation
  Future<void> compileCurrentFile() async {
    if (_currentFile == null || !_currentFile!.isKotlinFile) return;
    
    _isCompiling = true;
    notifyListeners();
    
    try {
      final result = await _compilationService.compileKotlinFile(_currentFile!);
      // Handle compilation result (you can add a compilation result provider)
    } catch (e) {
      // Handle compilation error
    } finally {
      _isCompiling = false;
      notifyListeners();
    }
  }

  // Private Methods
  void _resetEditor() {
    _undoStack.clear();
    _redoStack.clear();
    _searchQuery = '';
    _replaceText = '';
    _updateCounts();
  }

  void _addToUndoStack(String content) {
    _undoStack.add(content);
    if (_undoStack.length > 100) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _updateCounts() {
    if (_currentFile != null) {
      final content = _currentFile!.content;
      _charCount = content.length;
      _wordCount = content.isEmpty ? 0 : content.trim().split(RegExp(r'\s+')).length;
    } else {
      _charCount = 0;
      _wordCount = 0;
    }
  }

  bool _isWholeWord(String text, int start, int length) {
    final before = start > 0 ? text[start - 1] : ' ';
    final after = start + length < text.length ? text[start + length] : ' ';
    return !RegExp(r'\w').hasMatch(before) && !RegExp(r'\w').hasMatch(after);
  }

  void _scheduleAutoSave() {
    Future.delayed(const Duration(seconds: 5), () {
      if (_currentFile != null && _currentFile!.isModified) {
        _fileService.autoSave(_currentFile!);
      }
    });
  }
}