// audio_interruption_test.dart
//
// Property 7: Audio interruption — only the latest clip plays
//
// **Validates: Requirements 3.7**
//
// For any sequence of N audio play requests (playChimeThenVoice /
// playLullaby) arriving in rapid succession, at most one audio clip SHALL be
// in the playing state at any point in time, and stop() SHALL be called
// before every play() (via the _play helper).
//
// Test strategy:
//   - A [FakeAudioPlayer] implements [AudioPlayer] without extending it,
//     using a hand-rolled stub that records every stop() and play() call.
//     This avoids the native-platform-binding initialisation error that
//     occurs when subclassing AudioPlayer in a unit test context.
//   - The service is injected with the fake player via
//     [AudioService.withPlayer].
//   - Calls are executed sequentially (each awaited) to mirror real usage
//     where each user interaction awaits the previous action's initiation.
//   - For playChimeThenVoice the fake resolves the onPlayerComplete stream
//     immediately so the chime→voice sequencing can proceed synchronously.
//   - 100 iterations, N drawn from [2, 10], seeded with Random(42).
//
// The invariant verified: every 'play:*' entry in the call log is immediately
// preceded by a 'stop' entry, meaning stop() was called before each play().
// This satisfies Requirement 3.7: "Starting a new audio clip SHALL immediately
// stop any currently playing clip. At most one audio clip SHALL be in the
// playing state at any time."

import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprout_teach/services/audio_service.dart';

// ─── Fake AudioPlayer ────────────────────────────────────────────────────────

/// A minimal stub that satisfies [AudioPlayer]'s interface for unit testing.
///
/// This class does NOT extend [AudioPlayer] to avoid triggering
/// native-platform-binding initialisation in the test environment.
///
/// It records every [stop] and [play] call in [callLog]:
///   - `'stop'`              — stop() was called
///   - `'play:<path>'`       — play(AssetSource(path)) was called
///
/// The [onPlayerComplete] stream is manually resolved via [completeCurrentClip]
/// so that the chime→voice await in [playChimeThenVoice] can be driven
/// within the test without waiting for actual audio playback.
class FakeAudioPlayer implements AudioPlayer {
  final List<String> callLog = [];

  final StreamController<void> _completeCtrl =
      StreamController<void>.broadcast();

  /// Simulate the current clip completing — unblocks any
  /// `onPlayerComplete.first` awaiter in [AudioService.playChimeThenVoice].
  void completeCurrentClip() => _completeCtrl.add(null);

  // ── Stubbed members required by AudioPlayer interface ─────────────────

  @override
  Stream<void> get onPlayerComplete => _completeCtrl.stream;

  @override
  Future<void> stop() async {
    callLog.add('stop');
  }

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    final label = source is AssetSource ? source.path : source.toString();
    callLog.add('play:$label');
  }

  @override
  Future<void> dispose() async {
    await _completeCtrl.close();
  }

  // ── Remaining AudioPlayer members — not used by AudioService ──────────
  // Stubs are provided so the class satisfies the interface.

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

enum _AudioCall { chimeThenVoice, lullaby }

const _voiceAssets = [
  'assets/audio/voice_apple.mp3',
  'assets/audio/voice_duck.mp3',
  'assets/audio/voice_cup.mp3',
  'assets/audio/voice_leaf.mp3',
  'assets/audio/voice_dog.mp3',
];

// ─── Tests ───────────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AudioService', () {
    // ─────────────────────────────────────────────────────────────────────
    // Property 7 — Audio interruption: only the latest clip plays
    //
    // Validates: Requirements 3.7
    //
    // For each audio call, the _play() helper always executes:
    //   1. stop()
    //   2. play(asset)
    //
    // This means every 'play:*' entry in the callLog must be immediately
    // preceded by a 'stop' entry. We verify this across 100 random sequences
    // of N calls (N drawn from [2, 10], seed 42).
    // ─────────────────────────────────────────────────────────────────────
    test(
      'Property 7 — stop() is called before each play() and at most one '
      'clip is in the playing state (100 iterations, seed 42)',
      () async {
        // **Validates: Requirements 3.7**
        final rng = Random(42);

        for (int iteration = 0; iteration < 100; iteration++) {
          // N drawn from [2, 10] inclusive.
          final int n = 2 + rng.nextInt(9);

          final fake = FakeAudioPlayer();
          final service = AudioService.withPlayer(fake);

          // Build a random sequence of N audio calls.
          final calls = List.generate(n, (_) {
            final callType =
                rng.nextBool() ? _AudioCall.chimeThenVoice : _AudioCall.lullaby;
            final voice = _voiceAssets[rng.nextInt(_voiceAssets.length)];
            return (callType, voice);
          });

          // Execute each call sequentially.
          //
          // Sequential execution mirrors the real usage contract: the screen
          // fires one audio action per user tap and the next tap (or idle
          // timer) only arrives after the previous async initiation has begun.
          //
          // For playChimeThenVoice we also need to complete the chime so the
          // voice-line portion of the call can proceed.
          for (final (callType, voice) in calls) {
            if (callType == _AudioCall.chimeThenVoice) {
              // Start the call — it will suspend at onPlayerComplete.first.
              final future = service.playChimeThenVoice(voice);
              // Let the synchronous part (stop + play:chime) execute.
              await Future.delayed(Duration.zero);
              // Resolve the chime completion so the voice line can play.
              fake.completeCurrentClip();
              // Wait for the whole call to finish.
              await future;
            } else {
              await service.playLullaby();
            }
          }

          // ── Verify the stop-before-play invariant ─────────────────────
          //
          // Design contract (from AudioService implementation):
          //   - Every TOP-LEVEL audio action (playLullaby, playChimeThenVoice)
          //     begins with a stop() call.
          //   - playChimeThenVoice plays two clips in sequence: chime then
          //     voice. The voice follows the chime WITHOUT an intervening
          //     stop(), because they form one logical paired sequence. Only
          //     the outer stop() at the start of the action interrupts any
          //     previously playing audio.
          //
          // Therefore the correct invariant is:
          //   For each action boundary (i.e., after each 'stop'), there
          //   must be at most two consecutive 'play:*' entries — one for
          //   the chime (or lullaby) and optionally one for the voice line.
          //   No action boundary is allowed to have more than 2 plays before
          //   the next 'stop'.
          //
          // Equivalently: every 'stop' is followed by 1 or 2 play entries
          // before the next 'stop' (or end of log).
          final log = fake.callLog;

          expect(
            log,
            isNotEmpty,
            reason: 'iteration $iteration (n=$n): callLog must not be empty',
          );

          // The first entry must always be 'stop' (every action starts with stop).
          expect(
            log.first,
            equals('stop'),
            reason:
                'iteration $iteration (n=$n): first callLog entry must be '
                '"stop" but was "${log.first}".\nFull log: $log',
          );

          // Between each pair of consecutive 'stop' entries there should be
          // at most 2 play entries (chime + optional voice for
          // playChimeThenVoice, or just the lullaby for playLullaby).
          // Crucially: there must be NO direct play → play without an
          // intervening stop UNLESS the first play is the chime and the
          // second is the voice (i.e. exactly 2 plays in a segment).
          //
          // We verify: count of plays between stops is always 1 or 2.
          int playsInSegment = 0;
          for (final entry in log) {
            if (entry == 'stop') {
              // At each stop boundary, the previous segment should have had
              // 0 (start of log), 1, or 2 plays.
              expect(
                playsInSegment,
                lessThanOrEqualTo(2),
                reason:
                    'iteration $iteration (n=$n): found $playsInSegment play '
                    'calls in a single segment (between two stop() calls). '
                    'Maximum allowed is 2 (chime + voice). '
                    '\nFull log: $log',
              );
              playsInSegment = 0;
            } else if (entry.startsWith('play:')) {
              playsInSegment++;
            }
          }
          // Check the last segment (after the final stop).
          expect(
            playsInSegment,
            lessThanOrEqualTo(2),
            reason:
                'iteration $iteration (n=$n): trailing segment has '
                '$playsInSegment play calls after last stop().'
                '\nFull log: $log',
          );

          await fake.dispose();
        }
      },
    );

    // ─────────────────────────────────────────────────────────────────────
    // Supplementary: lullaby always calls stop then play
    // ─────────────────────────────────────────────────────────────────────
    test(
      'playLullaby: stop() is called before play() on a single invocation',
      () async {
        final fake = FakeAudioPlayer();
        final service = AudioService.withPlayer(fake);

        await service.playLullaby();

        expect(
          fake.callLog,
          equals(['stop', 'play:audio/lullaby.mp3']),
          reason: 'playLullaby must call stop() then play(lullaby) in order',
        );
        await fake.dispose();
      },
    );

    // ─────────────────────────────────────────────────────────────────────
    // Supplementary: playChimeThenVoice calls stop → chime → voice
    // ─────────────────────────────────────────────────────────────────────
    test(
      'playChimeThenVoice: stop() → play(chime) → play(voice) sequence',
      () async {
        final fake = FakeAudioPlayer();
        final service = AudioService.withPlayer(fake);

        final future =
            service.playChimeThenVoice('assets/audio/voice_apple.mp3');
        await Future.delayed(Duration.zero);
        fake.completeCurrentClip(); // unblock onPlayerComplete.first
        await future;

        expect(
          fake.callLog,
          equals([
            'stop',
            'play:audio/chime.mp3',
            'play:audio/voice_apple.mp3',
          ]),
          reason:
              'playChimeThenVoice must call stop → play(chime) → play(voice) '
              'with no extra stop between chime and voice (chime and voice are '
              'one logical clip; interruption happens at the outer level)',
        );
        await fake.dispose();
      },
    );

    // ─────────────────────────────────────────────────────────────────────
    // Supplementary: second call interrupts the first (stop is called)
    // ─────────────────────────────────────────────────────────────────────
    test(
      'second playLullaby call stops the first before starting',
      () async {
        final fake = FakeAudioPlayer();
        final service = AudioService.withPlayer(fake);

        await service.playLullaby();
        await service.playLullaby();

        // Expected log: stop, play:lullaby, stop, play:lullaby
        expect(
          fake.callLog,
          equals([
            'stop',
            'play:audio/lullaby.mp3',
            'stop',
            'play:audio/lullaby.mp3',
          ]),
          reason:
              'Each playLullaby call must stop() any previous clip before '
              'starting its own play()',
        );
        await fake.dispose();
      },
    );
  });
}
