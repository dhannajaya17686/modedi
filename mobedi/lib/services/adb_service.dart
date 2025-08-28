import 'dart:io';
import 'package:process_run/process_run.dart';

class AdbService {
  static const String _adbCommand = 'adb';
  bool _isConnected = false;

  Future<bool> checkConnection() async {
    try {
      final result = await Process.run(_adbCommand, ['devices']);
      final output = result.stdout as String;
      _isConnected = output.contains('device') && !output.contains('offline');
      return _isConnected;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  Future<ProcessResult> executeCommand(List<String> arguments) async {
    if (!_isConnected && !await checkConnection()) {
      throw Exception('ADB not connected. Please ensure device is connected and ADB is enabled.');
    }

    try {
      return await Process.run(_adbCommand, arguments);
    } catch (e) {
      throw Exception('Failed to execute ADB command: $e');
    }
  }

  Future<bool> setupKotlinCompiler() async {
    try {
      // Check if kotlinc is available on the connected device/emulator
      final result = await executeCommand(['shell', 'which', 'kotlinc']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  Future<String> pushFileToDevice(String localPath, String remotePath) async {
    final result = await executeCommand(['push', localPath, remotePath]);
    if (result.exitCode != 0) {
      throw Exception('Failed to push file to device: ${result.stderr}');
    }
    return remotePath;
  }
}