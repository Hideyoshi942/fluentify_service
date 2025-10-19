import 'dart:io';
import 'dart:typed_data';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

class AudioConverterService {
  /// Convert audio file to MP3 format
  static Future<String?> convertToMp3(String inputPath) async {
    if (kIsWeb) {
      // On web, we can't use FFmpeg, so we'll return the original path
      return inputPath;
    }

    try {
      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final outputPath =
          '${tempDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.mp3';

      // FFmpeg command to convert to MP3
      final command = '-i "$inputPath" -acodec mp3 -ab 128k "$outputPath"';

      // Execute FFmpeg command
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        // Check if output file exists
        final outputFile = File(outputPath);
        if (await outputFile.exists()) {
          return outputPath;
        }
      } else {
        final logs = await session.getLogs();
        print(
          'FFmpeg conversion failed. Logs: ${logs.map((log) => log.getMessage()).join('\n')}',
        );
      }
    } catch (e) {
      print('Error converting audio to MP3: $e');
    }

    return null;
  }

  /// Convert audio bytes to MP3 file
  static Future<String?> convertBytesToMp3(
    Uint8List audioBytes,
    String originalExtension,
  ) async {
    if (kIsWeb) {
      // On web, we can't use FFmpeg, so we'll return null
      return null;
    }

    try {
      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final inputPath =
          '${tempDir.path}/input_${DateTime.now().millisecondsSinceEpoch}.$originalExtension';
      final outputPath =
          '${tempDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.mp3';

      // Write bytes to temporary file
      final inputFile = File(inputPath);
      await inputFile.writeAsBytes(audioBytes);

      // FFmpeg command to convert to MP3
      final command = '-i "$inputPath" -acodec mp3 -ab 128k "$outputPath"';

      // Execute FFmpeg command
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        // Check if output file exists
        final outputFile = File(outputPath);
        if (await outputFile.exists()) {
          // Clean up input file
          if (await inputFile.exists()) {
            await inputFile.delete();
          }
          return outputPath;
        }
      } else {
        final logs = await session.getLogs();
        print(
          'FFmpeg conversion failed. Logs: ${logs.map((log) => log.getMessage()).join('\n')}',
        );
      }

      // Clean up input file
      if (await inputFile.exists()) {
        await inputFile.delete();
      }
    } catch (e) {
      print('Error converting audio bytes to MP3: $e');
    }

    return null;
  }

  /// Get audio file as bytes
  static Future<Uint8List?> getAudioBytes(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
    } catch (e) {
      print('Error reading audio file: $e');
    }
    return null;
  }

  /// Clean up temporary files
  static Future<void> cleanupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error cleaning up file: $e');
    }
  }
}
