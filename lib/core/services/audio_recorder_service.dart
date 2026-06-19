import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentPath;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    final filename =
        'speaking_${DateTime.now().millisecondsSinceEpoch}.m4a';
    final path = '${dir.path}/$filename';
    _currentPath = path;
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 96000,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: path,
    );
  }

  Future<File?> stop() async {
    final path = await _recorder.stop();
    final effective = path ?? _currentPath;
    _currentPath = null;
    if (effective == null) return null;
    final file = File(effective);
    if (!await file.exists()) return null;
    return file;
  }

  Future<void> cancel() async {
    await _recorder.cancel();
    _currentPath = null;
  }

  Future<bool> isRecording() => _recorder.isRecording();

  Stream<Amplitude> amplitudeStream({Duration? interval}) =>
      _recorder.onAmplitudeChanged(
        interval ?? const Duration(milliseconds: 200),
      );

  void dispose() {
    _recorder.dispose();
  }
}
