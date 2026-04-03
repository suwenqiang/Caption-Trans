import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Writes a per-run application log next to the launched executable.
class AppLogger {
  AppLogger._();

  static final AppLogger instance = AppLogger._();

  IOSink? _sink;
  String? _logPath;
  Future<void> _pendingWrite = Future<void>.value();

  String? get logPath => _logPath;

  Future<void> initialize() async {
    if (_sink != null || _logPath != null) {
      return;
    }

    try {
      final String executableDir = p.dirname(Platform.resolvedExecutable);
      final File logFile = File(p.join(executableDir, 'app.log'));
      await logFile.parent.create(recursive: true);
      _sink = logFile.openWrite(mode: FileMode.write);
      _logPath = logFile.path;
      info('App log initialized at ${logFile.path}');
      info('Executable: ${Platform.resolvedExecutable}');
    } catch (error, stackTrace) {
      stderr.writeln('Failed to initialize app.log: $error');
      stderr.writeln(stackTrace);
    }
  }

  void debug(String message) => _write('DEBUG', message);

  void info(String message) => _write('INFO', message);

  void warning(String message) => _write('WARN', message);

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    final StringBuffer buffer = StringBuffer(message);
    if (error != null) {
      buffer.write('\n$error');
    }
    if (stackTrace != null) {
      buffer.write('\n$stackTrace');
    }
    _write('ERROR', buffer.toString());
  }

  void _write(String level, String message) {
    final IOSink? sink = _sink;
    if (sink == null) {
      stderr.writeln('[AppLogger][$level] $message');
      return;
    }

    final String timestamp = DateTime.now().toIso8601String();
    final List<String> lines = message
        .split('\n')
        .map((String line) => '[$timestamp] [$level] $line')
        .toList(growable: false);

    _pendingWrite = _pendingWrite.then((_) async {
      for (final String line in lines) {
        sink.writeln(line);
      }
      await sink.flush();
    }).catchError((Object error, StackTrace stackTrace) {
      stderr.writeln('Failed to write app.log: $error');
      stderr.writeln(stackTrace);
    });
  }
}
