class CompilationResult {
  final bool success;
  final String output;
  final List<CompilationError> errors;
  final DateTime timestamp;

  CompilationResult({
    required this.success,
    required this.output,
    required this.errors,
    required this.timestamp,
  });
}

class CompilationError {
  final int line;
  final int column;
  final String message;
  final String severity;

  CompilationError({
    required this.line,
    required this.column,
    required this.message,
    required this.severity,
  });
}