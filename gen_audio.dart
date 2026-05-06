import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

void writeWav(String path, double freq, int durationMs, {double volume = 0.3}) {
  const sampleRate = 44100;
  const bitsPerSample = 16;
  const numChannels = 1;
  final numSamples = (sampleRate * durationMs / 1000).toInt();
  final dataSize = numSamples * numChannels * (bitsPerSample ~/ 8);
  final fileSize = 36 + dataSize;

  final buffer = ByteData(44 + dataSize);
  int offset = 0;

  // RIFF header
  void writeString(String s) {
    for (int i = 0; i < s.length; i++) {
      buffer.setUint8(offset++, s.codeUnitAt(i));
    }
  }

  writeString('RIFF');
  buffer.setUint32(offset, fileSize, Endian.little);
  offset += 4;
  writeString('WAVE');
  writeString('fmt ');
  buffer.setUint32(offset, 16, Endian.little);
  offset += 4;
  buffer.setUint16(offset, 1, Endian.little);
  offset += 2; // PCM
  buffer.setUint16(offset, numChannels, Endian.little);
  offset += 2;
  buffer.setUint32(offset, sampleRate, Endian.little);
  offset += 4;
  buffer.setUint32(offset, sampleRate * numChannels * (bitsPerSample ~/ 8), Endian.little);
  offset += 4;
  buffer.setUint16(offset, numChannels * (bitsPerSample ~/ 8), Endian.little);
  offset += 2;
  buffer.setUint16(offset, bitsPerSample, Endian.little);
  offset += 2;
  writeString('data');
  buffer.setUint32(offset, dataSize, Endian.little);
  offset += 4;

  // Write samples
  for (int i = 0; i < numSamples; i++) {
    double t = i / sampleRate;
    double envelope = (i < sampleRate * 0.01 ? i / (sampleRate * 0.01) : 1.0) *
        (1.0 - i / numSamples).clamp(0.0, 1.0);
    double sample = volume * envelope * sin(2 * pi * freq * t);
    int val = (sample * 32767).toInt().clamp(-32768, 32767);
    buffer.setInt16(offset, val, Endian.little);
    offset += 2;
  }

  File(path).writeAsBytesSync(buffer.buffer.asUint8List());
  print('Created: $path');
}

void main() {
  // Pass sound - clean high ding
  writeWav('assets/audio/pass.wav', 1200, 120, volume: 0.4);
  // Death sound - low thud
  writeWav('assets/audio/death.wav', 80, 300, volume: 0.5);
  // New best - rising tone
  writeWav('assets/audio/new_best.wav', 880, 400, volume: 0.4);
  // Combo - deeper chime
  writeWav('assets/audio/combo.wav', 523, 250, volume: 0.35);
  print('All audio files generated!');
}
