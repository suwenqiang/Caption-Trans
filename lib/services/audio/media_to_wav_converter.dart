import 'dart:io';

import 'package:caption_trans/converter/ffmpeg_macos.dart';
import 'package:caption_trans/converter/ffmpeg_windows.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Converts media input into WhisperX-ready WAV audio.
class MediaToWavConverter {
  /// Convert [inputPath] to 16kHz mono 16-bit WAV if needed.
  ///
  /// If [inputPath] is already a WAV file, returns [inputPath].
  Future<String> ensureWhisperxWav(String inputPath) async {
    if (p.extension(inputPath).toLowerCase() == '.wav') {
      return inputPath;
    }

    final tempDir = await getTemporaryDirectory();
    final outputDir = Directory(
      p.join(tempDir.path, 'caption_trans', 'whisperx'),
    );
    await outputDir.create(recursive: true);

    final outputPath = p.join(
      outputDir.path,
      '${p.basenameWithoutExtension(inputPath)}_${DateTime.now().microsecondsSinceEpoch}.wav',
    );

    if (Platform.isMacOS) {
      await FFmpegMacOsConverter.convertToWav(
        inputPath: inputPath,
        outputPath: outputPath,
      );
      return outputPath;
    }

    if (Platform.isWindows) {
      await FFmpegWindowsConverter.convertToWav(
        inputPath: inputPath,
        outputPath: outputPath,
      );
      return outputPath;
    }

    if (Platform.isLinux) {
      await _convertWithSystemFfmpeg(
        inputPath: inputPath,
        outputPath: outputPath,
      );
      return outputPath;
    }

    throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
  }

  Future<void> _convertWithSystemFfmpeg({
    required String inputPath,
    required String outputPath,
  }) async {
    final ProcessResult result = await Process.run('ffmpeg', <String>[
      '-y',
      '-i',
      inputPath,
      '-map',
      '0:a:0',
      '-af',
      'aresample=async=1:first_pts=0',
      '-ar',
      '16000',
      '-ac',
      '1',
      '-c:a',
      'pcm_s16le',
      outputPath,
    ]);

    if (result.exitCode != 0) {
      throw Exception(
        'FFmpeg conversion failed on Linux '
        '(code: ${result.exitCode}). ${result.stderr}',
      );
    }
  }
}
