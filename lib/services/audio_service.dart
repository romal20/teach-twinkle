import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Singleton audio service wrapping [AudioPlayer].
///
/// Guarantees:
/// - Only one clip plays at a time (stop → play pattern).
/// - Audio failures are swallowed and logged via [debugPrint];
///   they never throw or block the visual sequence.
/// - Chime → voice sequencing uses [onPlayerComplete] to avoid
///   busy-waiting.
class AudioService {
  // ── Singleton ──────────────────────────────────────────────────────────
  AudioService._internal() : _player = AudioPlayer();

  static final AudioService _instance = AudioService._internal();

  factory AudioService() => _instance;

  /// Creates an [AudioService] with an injected [AudioPlayer].
  ///
  /// This constructor is intended for testing only. It bypasses the singleton
  /// and allows a mock player to be supplied.
  @visibleForTesting
  AudioService.withPlayer(this._player);

  // ── Internal player ────────────────────────────────────────────────────
  final AudioPlayer _player;

  // ── Private helpers ────────────────────────────────────────────────────

  /// Stop any currently playing audio then start [asset].
  ///
  /// [asset] must be a path relative to the Flutter asset root, e.g.
  /// `'assets/audio/chime.mp3'`.
  Future<void> _play(String asset) async {
    await _player.stop();
    await _player.play(AssetSource(asset));
  }

  // ── Public API ─────────────────────────────────────────────────────────

  /// Play the discovery chime (`assets/audio/chime.mp3`).
  Future<void> playChime() async {
    try {
      await _play('audio/chime.mp3');
    } catch (e) {
      debugPrint('AudioService.playChime error: $e');
    }
  }

  /// Play an arbitrary voice line identified by [assetPath].
  ///
  /// [assetPath] should be the full asset path, e.g.
  /// `'assets/audio/voice_apple.mp3'`. The `assets/` prefix is stripped
  /// before passing to [AssetSource], which expects a path relative to the
  /// assets root.
  Future<void> playVoiceLine(String assetPath) async {
    try {
      // AssetSource expects the path WITHOUT the leading 'assets/' prefix.
      final source = _stripAssetsPrefix(assetPath);
      await _play(source);
    } catch (e) {
      debugPrint('AudioService.playVoiceLine error: $e');
    }
  }

  /// Play the sleep lullaby (`assets/audio/lullaby.mp3`).
  Future<void> playLullaby() async {
    try {
      await _play('audio/lullaby.mp3');
    } catch (e) {
      debugPrint('AudioService.playLullaby error: $e');
    }
  }

  /// Stop any currently playing audio immediately.
  Future<void> stopAll() async {
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('AudioService.stopAll error: $e');
    }
  }

  /// Play the discovery chime, wait for it to finish, then play [voiceAsset].
  ///
  /// [voiceAsset] should be the full asset path, e.g.
  /// `'assets/audio/voice_apple.mp3'`.
  ///
  /// Uses [onPlayerComplete] to sequence without busy-waiting.
  Future<void> playChimeThenVoice(String voiceAsset) async {
    try {
      // Stop whatever is playing, then start chime.
      await _player.stop();
      await _player.play(AssetSource('audio/chime.mp3'));

      // Wait for chime to finish before starting the voice line.
      await _player.onPlayerComplete.first;

      final source = _stripAssetsPrefix(voiceAsset);
      await _player.play(AssetSource(source));
    } catch (e) {
      debugPrint('AudioService.playChimeThenVoice error: $e');
    }
  }

  // ── Utilities ──────────────────────────────────────────────────────────

  /// Remove the leading `'assets/'` prefix that Flutter asset paths carry,
  /// since [AssetSource] already prepends it internally.
  static String _stripAssetsPrefix(String assetPath) {
    const prefix = 'assets/';
    if (assetPath.startsWith(prefix)) {
      return assetPath.substring(prefix.length);
    }
    return assetPath;
  }

  /// Release the underlying [AudioPlayer]. Call from your top-level
  /// dispose if the service needs to be torn down (e.g. in tests).
  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (e) {
      debugPrint('AudioService.dispose error: $e');
    }
  }
}
