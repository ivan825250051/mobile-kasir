import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

class BeepUtil {
  static final AudioPlayer _player = AudioPlayer();
  static Uint8List? _cachedWav;

  static Uint8List _buildBeepWav() {
    const int sampleRate = 44100;
    const double durationSec = 0.12;
    const double freq = 880.0;
    const double amplitude = 0.14;
    final int numSamples = (sampleRate * durationSec).round();
    final int dataSize = numSamples * 2;
    final buffer = ByteData(44 + dataSize);

    void writeString(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeString(0, 'RIFF');
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little);
    buffer.setUint16(22, 1, Endian.little);
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    writeString(36, 'data');
    buffer.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final fade = i > numSamples - 400 ? (numSamples - i) / 400.0 : 1.0;
      final sample = (sin(2 * pi * freq * t) * amplitude * fade * 32767)
          .round()
          .clamp(-32768, 32767);
      buffer.setInt16(44 + i * 2, sample, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  static Future<void> playBeep() async {
    try {
      _cachedWav ??= _buildBeepWav();
      await _player.stop();
      await _player.play(BytesSource(_cachedWav!));
    } catch (_) {}
  }
}
