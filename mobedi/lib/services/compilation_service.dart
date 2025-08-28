import 'dart:convert';
import 'dart:io';
import '../models/compilation_result.dart';
import '../models/file_model.dart';
import 'adb_service.dart';

class CompilationService {
  final AdbService _adbService = AdbService();

  Future<CompilationResult> compileKotlinFile(FileModel file) async {
    try {
      // First, save the file temporarily for compilation
      final tempFile = await _createTempFile(file);
      
      // Send compilation command via ADB
      final result = await _adbService.executeCommand([
        'shell',
        'kotlinc',
        tempFile.path,
        '-include-runtime',
        '-d',
        '${tempFile.path}.jar'
      ]);

      // Parse compilation output
      final errors = _parseCompilationErrors(result.stderr);
      final success = result.exitCode == 0;

      return CompilationResult(
        success: success,
        output: result.stdout,
        errors: errors,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      return CompilationResult(
        success: false,
        output: '',
        errors: [
          CompilationError(
            line: 0,
            column: 0,
            message: 'Compilation failed: $e',
            severity: 'error',
          )
        ],
        timestamp: DateTime.now(),
      );
    }
  }

  Future<File> _createTempFile(FileModel file) async {
    final tempDir = await Directory.systemTemp.createTemp('kotlin_compile');
    final tempFile = File('${tempDir.path}/${file.name}');
    await tempFile.writeAsString(file.content);
    return tempFile;
  }

  List<CompilationError> _parseCompilationErrors(String stderr) {
    final errors = <CompilationError>[];
    final lines = stderr.split('\n');

    for (final line in lines) {
      if (line.isEmpty) continue;
      
      // Parse Kotlin compiler error format
      final errorRegex = RegExp(r'(.+\.kt):(\d+):(\d+):\s*(error|warning):\s*(.+)');
      final match = errorRegex.firstMatch(line);
      
      if (match != null) {
        errors.add(CompilationError(
          line: int.parse(match.group(2)!),
          column: int.parse(match.group(3)!),
          message: match.group(5)!,
          severity: match.group(4)!,
        ));
      }
    }

    return errors;
  }
}