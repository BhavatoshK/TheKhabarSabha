import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// "खबर सुनें" – Hindi text-to-speech (phone ke Google TTS engine se, free)
class TtsService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
  List<String> _chunks = [];
  int _index = 0;
  int? currentPostId;
  bool playing = false;
  bool paused = false;
  bool _ready = false;

  double get progress =>
      _chunks.isEmpty ? 0 : (_index / _chunks.length).clamp(0.0, 1.0);

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    await _tts.awaitSpeakCompletion(false);
    try {
      final ok = await _tts.isLanguageAvailable('hi-IN');
      await _tts.setLanguage(ok == true ? 'hi-IN' : 'hi');
    } catch (_) {
      await _tts.setLanguage('hi-IN');
    }
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      if (!playing) return;
      _index++;
      if (_index < _chunks.length) {
        _speakCurrent();
      } else {
        stop();
      }
    });
    _tts.setErrorHandler((_) => stop());
  }

  Future<void> play(int postId, String title, String body, double rate) async {
    await _init();
    await _tts.stop();
    await _tts.setSpeechRate(rate);
    currentPostId = postId;
    _chunks = _split('$title।\n$body');
    _index = 0;
    playing = true;
    paused = false;
    notifyListeners();
    _speakCurrent();
  }

  Future<void> pause() async {
    paused = true;
    playing = false;
    await _tts.stop(); // Android par chunk ke shuru se resume hoga
    notifyListeners();
  }

  Future<void> resume(double rate) async {
    if (_chunks.isEmpty) return;
    await _tts.setSpeechRate(rate);
    playing = true;
    paused = false;
    notifyListeners();
    _speakCurrent();
  }

  Future<void> stop() async {
    playing = false;
    paused = false;
    _chunks = [];
    _index = 0;
    currentPostId = null;
    await _tts.stop();
    notifyListeners();
  }

  void _speakCurrent() {
    if (_index < _chunks.length) {
      _tts.speak(_chunks[_index]);
      notifyListeners();
    }
  }

  /// Lambe text ko chhote hisson me todna (Android TTS ki seema ~4000 akshar)
  List<String> _split(String text) {
    final sentences = text
        .split(RegExp(r'(?<=[।!?\.])\s+|\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final out = <String>[];
    var buf = StringBuffer();
    for (final s in sentences) {
      if (buf.length + s.length > 350 && buf.isNotEmpty) {
        out.add(buf.toString());
        buf = StringBuffer();
      }
      buf.write('$s ');
    }
    if (buf.isNotEmpty) out.add(buf.toString());
    return out;
  }
}
