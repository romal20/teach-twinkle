import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// TTS service for vocabulary pronunciation.
///
/// Speaks ONLY the vocabulary word — no reactions, no extra sounds.
/// Blocks further interaction until speech fully completes.
/// Web-safe: uses setCompletionHandler on web, awaitSpeakCompletion on native.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _speaking = false;

  // Callback fired when speech finishes — used to unlock interaction
  VoidCallback? _onComplete;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('en-US');
      // Improved speech rate for Android/Web consistency
      await _tts.setSpeechRate(1.0);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.05);
      // Native waits for speech completion
      await _tts.awaitSpeakCompletion(true);

      _tts.setCompletionHandler(_handleComplete);

      _initialized = true;
    } catch (e) {
      debugPrint('TtsService init error: $e');
    }
  }

  void _handleComplete() {
    _speaking = false;

    final callback = _onComplete;
    _onComplete = null;

    callback?.call();
  }

  /// Speaks a vocabulary word.
  ///
  /// Example:
  /// Apple -> "Apple"
  /// Dog -> "Dog"
  /// Cup -> "Cup"
  Future<void> speakWord(
    String word, {
    VoidCallback? onDone,
  }) async {
    try {
      await _ensureInit();

      if (_speaking) {
        await _tts.stop();
      }

      _speaking = true;
      _onComplete = onDone;

      if (kIsWeb) {
        _tts.setCompletionHandler(() {
          _speaking = false;
          _onComplete = null;
          onDone?.call();
        });

        await _tts.speak(word.trim());
      } else {
        await _tts.speak(word.trim());

        _speaking = false;
        _onComplete = null;

        onDone?.call();
      }
    } catch (e) {
      _speaking = false;
      _onComplete = null;

      onDone?.call();

      debugPrint('TtsService.speakWord error: $e');
    }
  }

  /// Completion screen speech.
  Future<void> speakCompletion({
    VoidCallback? onDone,
  }) async {
    try {
      await _ensureInit();

      if (_speaking) {
        await _tts.stop();
      }

      _speaking = true;

      if (kIsWeb) {
        _tts.setCompletionHandler(() {
          _speaking = false;
          onDone?.call();
        });

        await _tts.speak(
          'Twinkle learned five things today!',
        );
      } else {
        await _tts.speak(
          'Twinkle learned five things today!',
        );

        _speaking = false;
        onDone?.call();
      }
    } catch (e) {
      _speaking = false;
      onDone?.call();

      debugPrint(
        'TtsService.speakCompletion error: $e',
      );
    }
  }

  bool get isSpeaking => _speaking;

  Future<void> stop() async {
    _speaking = false;
    _onComplete = null;

    try {
      _tts.setCompletionHandler(() {});
      await _tts.stop();
    } catch (e) {
      debugPrint('TtsService.stop error: $e');
    }
  }
}