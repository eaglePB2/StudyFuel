// Writes assets/sounds/new_order.wav: a two-note "ding-dong" synthesised from
// sine waves, so the sound is original to this project (CC0).
// Run from app/: dart run tool/generate_alert_sound.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _sampleRate = 22050;
const _notes = [(hz: 880.0, ms: 280), (hz: 1174.66, ms: 420)]; // A5, D6

Uint8List _wav() {
  final samples = <int>[];
  for (final n in _notes) {
    final count = _sampleRate * n.ms ~/ 1000;
    for (var i = 0; i < count; i++) {
      final t = i / _sampleRate;
      // 5 ms attack, then an exponential decay: a struck-bell feel.
      final env = min(1.0, i / (_sampleRate * 0.005)) * exp(-5 * i / count);
      final wave = sin(2 * pi * n.hz * t) + 0.3 * sin(2 * pi * 2 * n.hz * t);
      samples.add((wave / 1.3 * env * 0.8 * 32767).round());
    }
  }
  final data = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(i * 2, samples[i], Endian.little);
  }
  final header = ByteData(44);
  void tag(int at, String s) {
    for (var i = 0; i < 4; i++) {
      header.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  header.setUint32(4, 36 + data.lengthInBytes, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  header.setUint32(16, 16, Endian.little); // PCM chunk size
  header.setUint16(20, 1, Endian.little); // PCM
  header.setUint16(22, 1, Endian.little); // mono
  header.setUint32(24, _sampleRate, Endian.little);
  header.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
  header.setUint16(32, 2, Endian.little); // block align
  header.setUint16(34, 16, Endian.little); // bits per sample
  tag(36, 'data');
  header.setUint32(40, data.lengthInBytes, Endian.little);
  return Uint8List.fromList([
    ...header.buffer.asUint8List(),
    ...data.buffer.asUint8List(),
  ]);
}

void main() {
  File('assets/sounds/new_order.wav')
    ..createSync(recursive: true)
    ..writeAsBytesSync(_wav());
}
