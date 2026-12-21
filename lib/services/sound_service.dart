import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playFood({required bool enabled}) {
    return _playTone(enabled: enabled, frequency: 620, durationMs: 70);
  }

  Future<void> playGameOver({required bool enabled}) {
    return _playTone(enabled: enabled, frequency: 180, durationMs: 230);
  }

  Future<void> playButton({required bool enabled}) {
    return _playTone(enabled: enabled, frequency: 520, durationMs: 45);
  }

  Future<void> _playTone({
    required bool enabled,
    required double frequency,
    required int durationMs,
  }) async {
    if (!enabled) {
      return;
    }

    try {
      await _player.stop();
      await _player.play(
        BytesSource(_createTone(frequency, durationMs), mimeType: 'audio/wav'),
      );
    } on Object catch (exception, stackTrace) {
      debugPrint('SOUND_PLAY_ERROR: $exception');
      debugPrint('SOUND_PLAY_STACK: $stackTrace');
    }
  }

  Uint8List _createTone(double frequency, int durationMs) {
    const sampleRate = 22050;
    final sampleCount = (sampleRate * durationMs / 1000).round();
    final dataSize = sampleCount * 2;
    final bytes = ByteData(44 + dataSize);

    void writeAscii(int offset, String value) {
      for (var index = 0; index < value.length; index++) {
        bytes.setUint8(offset + index, value.codeUnitAt(index));
      }
    }

    writeAscii(0, 'RIFF');
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little);
    bytes.setUint16(22, 1, Endian.little);
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(28, sampleRate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);

    for (var index = 0; index < sampleCount; index++) {
      final progress = index / sampleCount;
      final envelope = (1 - progress).clamp(0.0, 1.0);
      final amplitude =
          sin(2 * pi * frequency * index / sampleRate) * 0.28 * envelope;
      bytes.setInt16(
        44 + index * 2,
        (amplitude * 32767).round(),
        Endian.little,
      );
    }

    return bytes.buffer.asUint8List();
  }

  Future<void> dispose() => _player.dispose();
}
