// teach_controller_test.dart
//
// Property-based tests for TeachController.
//
// Property 4: Glow level increment and progress fill are always consistent
// Validates: Requirements 2.7, 2.8

import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprout_teach/controllers/teach_controller.dart';

/// Build a [TeachController] in a teaching state at [targetGlowLevel].
///
/// Since there is no direct setter for glowLevel, we drive it to the desired
/// level by calling [onObjectTapped] the appropriate number of times after
/// starting round 0.
///
/// All calls happen inside [fakeAsync] so that scheduled timers (including the
/// 100 ms delayed [_triggerCelebration] callback) can be advanced / discarded
/// without firing against an already-disposed object.
TeachController _buildControllerAt(int targetGlowLevel) {
  final controller = TeachController();
  controller.startRound(0);
  for (int i = 0; i < targetGlowLevel; i++) {
    controller.onObjectTapped();
  }
  return controller;
}

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TeachController', () {
    // ─────────────────────────────────────────────────────────────────────
    // Property 4 — Glow level increment and progress fill are always
    //              consistent
    //
    // Validates: Requirements 2.7, 2.8
    //
    // For any glowLevel G in [0, 4], after onObjectTapped():
    //   • glowLevel == G + 1
    //   • progressStars[G] == true  (the star at the old index is now filled)
    //
    // 100 iterations, seeded with Random(42) for reproducibility.
    // ─────────────────────────────────────────────────────────────────────
    test(
      'Property 4 — glowLevel increments by 1 and matching star is filled '
      '(100 iterations, seed 42)',
      () {
        final rng = Random(42);

        for (int iteration = 0; iteration < 100; iteration++) {
          // Pick a random starting glow level in [0, 4].
          final int startLevel = rng.nextInt(5); // 0..4 inclusive

          // Run entirely inside fakeAsync so that any timers scheduled by
          // the controller (e.g., the 100 ms _triggerCelebration callback
          // when glowLevel reaches 5, or the 30 s sleep timer) are
          // controlled by us and do not leak into the test environment.
          fakeAsync((fake) {
            final controller = _buildControllerAt(startLevel);

            // Pre-condition: confirm we reached the expected starting level.
            expect(
              controller.glowLevel,
              startLevel,
              reason:
                  'iteration $iteration: setup failed — '
                  'expected glowLevel $startLevel',
            );

            // The star at index [startLevel] must NOT be filled yet.
            expect(
              controller.progressStars[startLevel],
              isFalse,
              reason:
                  'iteration $iteration: progressStars[$startLevel] should '
                  'be unfilled before tap',
            );

            // ── Act ───────────────────────────────────────────────────────
            controller.onObjectTapped();

            // ── Assert Req 2.7: glowLevel == old + 1 ─────────────────────
            expect(
              controller.glowLevel,
              startLevel + 1,
              reason:
                  'iteration $iteration: glowLevel should be '
                  '${startLevel + 1} after tap from $startLevel',
            );

            // ── Assert Req 2.8: star at old index is now filled ───────────
            expect(
              controller.progressStars[startLevel],
              isTrue,
              reason:
                  'iteration $iteration: progressStars[$startLevel] should '
                  'be true after tap',
            );

            // Advance fake time past all pending timers so they fire (and
            // complete) before we dispose the controller.
            fake.elapse(const Duration(seconds: 31));

            controller.dispose();
          });
        }
      },
    );
  });
}
