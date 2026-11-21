import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService instance = TtsService._();

  TtsService._();

  FlutterTts? _tts;
  String? _voiceKey;
  String? _lastError;

  static const List<String> _maleHints = [
    'male',
    'man',
    'maged',
    'mahmoud',
    'mohamed',
    'omar',
    'kareem',
    'karim',
    'youssef',
    'david',
    'daniel',
    'george',
  ];

  static const List<String> _femaleHints = [
    'female',
    'woman',
    'salma',
    'sara',
    'zira',
    'samantha',
    'karen',
    'moira',
  ];

  bool get isReady => _tts != null;
  String? get lastError => _lastError;

  Future<FlutterTts> _engine() async {
    final existing = _tts;
    if (existing != null) return existing;
    final tts = FlutterTts();
    tts.setErrorHandler((message) => _lastError = message.toString());
    await tts.awaitSpeakCompletion(true);
    await tts.setQueueMode(0);
    await tts.setSilence(0);
    _tts = tts;
    return tts;
  }

  Future<void> configure({required String languageCode, required double rate}) async {
    try {
      final tts = await _engine();
      await tts.setSpeechRate(rate.clamp(0.5, 1.0).toDouble());
      await tts.setPitch(languageCode == 'ar' ? 0.88 : 0.95);
      await tts.setVolume(1.0);
      await _applyVoice(tts, languageCode);
    } catch (_) {}
  }

  Future<void> _applyVoice(FlutterTts tts, String languageCode) async {
    final wanted = languageCode == 'ar' ? 'ar' : 'en';
    if (_voiceKey == wanted) return;
    List<dynamic> voices = const [];
    try {
      voices = (await tts.getVoices as List?) ?? const [];
    } catch (_) {}
    Map<dynamic, dynamic>? best;
    var bestScore = -1000;
    for (final voice in voices) {
      if (voice is! Map) continue;
      final locale = (voice['locale'] ?? '').toString().toLowerCase();
      if (!locale.startsWith(wanted)) continue;
      final name = (voice['name'] ?? '').toString().toLowerCase();
      var score = wanted == 'en' ? 10 : 0;
      if (wanted == 'ar' && locale.startsWith('ar-sa')) score += 25;
      if (wanted == 'ar' && locale.startsWith('ar-eg')) score += 15;
      if (_maleHints.any(name.contains)) score += 40;
      if (_femaleHints.any(name.contains)) score -= 80;
      if (score > bestScore) {
        bestScore = score;
        best = voice;
      }
    }
    if (best != null) {
      try {
        await tts.setVoice(Map<String, String>.from(best.map((k, v) => MapEntry(k.toString(), v.toString()))));
        _voiceKey = wanted;
        return;
      } catch (_) {}
    }
    try {
      await tts.setLanguage(languageCode == 'ar' ? 'ar-SA' : 'en-US');
      _voiceKey = wanted;
    } catch (_) {}
  }

  Future<void> speak(String text, {required String languageCode, required double rate}) async {
    final clean = _clean(text);
    if (clean.isEmpty) return;
    try {
      final tts = await _engine();
      await tts.stop();
      await configure(languageCode: languageCode, rate: rate);
      for (final chunk in _chunks(clean)) {
        await tts.speak(chunk, focus: true);
      }
    } catch (_) {}
  }

  Future<void> stop() async {
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {}
  }

  String _clean(String text) => text
      .replaceAll(RegExp(r'[\*`#|>]'), '')
      .replaceAll(RegExp(r'^\s*[-•]\s*', multiLine: true), '')
      .replaceAll(RegExp(r'\d+[)\.]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  List<String> _chunks(String text, [int maxLength = 180]) {
    if (text.length <= maxLength) return [text];
    final chunks = <String>[];
    var current = '';
    for (final word in text.split(' ')) {
      final candidate = current.isEmpty ? word : '$current $word';
      if (candidate.length > maxLength && current.isNotEmpty) {
        chunks.add(current);
        current = word;
      } else {
        current = candidate;
      }
    }
    if (current.isNotEmpty) chunks.add(current);
    return chunks;
  }
}
