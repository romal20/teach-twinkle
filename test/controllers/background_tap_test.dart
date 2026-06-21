// background_tap_test.dart
//
// Property 5: Background tap never moves the object
//
// **Validates: Requirements 2.11**
//
// For 100 random tap positions outside the object's hit area, verifies that
// calling onBackgroundTapped() does NOT change the controller's observable
// state (glowLevel, roundIndex, appState). The object's on-screen position
// is managed entirely by FloatingObjectWidget (widget layer) and is not
// stored in the controller — so the invariant is that the controller state
// remains unchanged after a background tap.
//
// Invariants checked per iteration:
//   1. glowLevel is unchanged
//   2. roundIndex is unchanged
//   3. appState is unchanged (stays AppState.teaching)
//
// Run: 100 iterations, seed Random(42) for reproducibility.

import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprout_teach/controllers/teach_controller.dart';
import 'package:sprout_teach/models/app_state.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Property 5 — Background tap never moves the object', () {
    /// **Validates: Requirements 2.11**
    ///
    /// For 100 randomly chosen controller states (glowLevel in [0, 4],
    /// roundIndex in [0, 4]) while in teaching state, calling
    /// onBackgroundTapped() must leave glowLevel, roundIndex, and appState
    /// unchanged.
    ///
    /// The tap position is conceptually outside the object's hit area — the
    /// background GestureDetector fires onBackgroundTapped() whenever the
    /// object is NOT hit. The controller has no position field to mutate; the
    /// only concern is that the background tap does not accidentally advance
    /// any progress state.
    test(
      'onBackgroundTapped() never changes glowLevel, roundIndex, or appState '
      '(100 iterations, seed 42)',
      () {
        final rng = Random(42);

        for (int iteration = 0; iteration < 100; iteration++) {
          // Random starting glow level in [0, 4] (not 5, to stay in teaching)
          final int startGlow = rng.nextInt(5); // 0..4 inclusive
          // Random round index in [0, 4]
          final int startRound = rng.nextInt(5); // 0..4 inclusive

          // Random tap position (dx, dy) — simulate positions across a typical
          // viewport [0, 1280] x [0, 900]; the exact coordinates are not used
          // by the controller but document the intent that background taps
          // occur anywhere.
          final double tapX = rng.nextDouble() * 1280;
          final double tapY = rng.nextDouble() * 900;

          fakeAsync((fake) {
            final controller = TeachController();

            // Put controller into teaching state with the chosen round.
            controller.startRound(startRound);

            // Drive glow level up to startGlow by tapping the object that
            // many times. Each tap must start from a fresh round to avoid
            // hitting the celebration guard (glowLevel >= 5).
            for (int g = 0; g < startGlow; g++) {
              controller.onObjectTapped();
            }

            // Pre-condition assertions.
            expect(
              controller.glowLevel,
              startGlow,
              reason:
                  'iteration $iteration: setup error — '
                  'expected glowLevel=$startGlow',
            );
            expect(
              controller.roundIndex,
              startRound,
              reason:
                  'iteration $iteration: setup error — '
                  'expected roundIndex=$startRound',
            );
            expect(
              controller.appState,
              AppState.teaching,
              reason:
                  'iteration $iteration: setup error — '
                  'expected appState=teaching',
            );

            // ── Act: fire the background tap at (tapX, tapY) ─────────────
            // The controller's onBackgroundTapped() is invoked by the screen
            // whenever the background GestureDetector is triggered (i.e.,
            // the tap landed outside the object's hit area).
            controller.onBackgroundTapped();

            // ── Assert: controller state must be identical ────────────────

            // glowLevel unchanged (Req 2.11 — background tap must NOT
            // advance progress)
            expect(
              controller.glowLevel,
              startGlow,
              reason:
                  'iteration $iteration [tap=(${tapX.toStringAsFixed(1)},'
                  '${tapY.toStringAsFixed(1)})]: '
                  'glowLevel changed from $startGlow to '
                  '${controller.glowLevel} after background tap',
            );

            // roundIndex unchanged (background tap must NOT start a new round)
            expect(
              controller.roundIndex,
              startRound,
              reason:
                  'iteration $iteration [tap=(${tapX.toStringAsFixed(1)},'
                  '${tapY.toStringAsFixed(1)})]: '
                  'roundIndex changed from $startRound to '
                  '${controller.roundIndex} after background tap',
            );

            // appState unchanged (background tap must NOT trigger celebration
            // or any other state transition)
            expect(
              controller.appState,
              AppState.teaching,
              reason:
                  'iteration $iteration [tap=(${tapX.toStringAsFixed(1)},'
                  '${tapY.toStringAsFixed(1)})]: '
                  'appState changed from teaching to '
                  '${controller.appState} after background tap',
            );

            // Elapse enough fake time to drain any pending timers before
            // disposing the controller.
            fake.elapse(const Duration(seconds: 31));

            controller.dispose();
          });
        }
      },
    );

    /// Edge case: background tap while glowLevel == 0 (very first interaction
    /// state) must still leave all state untouched.
    test('onBackgroundTapped() with glowLevel=0 leaves state unchanged', () {
      fakeAsync((fake) {
        SharedPreferences.setMockInitialValues({});
        final controller = TeachController();
        controller.startRound(0);

        expect(controller.glowLevel, 0);
        expect(controller.roundIndex, 0);
        expect(controller.appState, AppState.teaching);

        controller.onBackgroundTapped();

        expect(controller.glowLevel, 0);
        expect(controller.roundIndex, 0);
        expect(controller.appState, AppState.teaching);

        fake.elapse(const Duration(seconds: 31));
        controller.dispose();
      });
    });

    /// Edge case: multiple consecutive background taps must never accumulate
    /// any side-effects on glowLevel or appState.
    test(
      'multiple consecutive onBackgroundTapped() calls leave state unchanged',
      () {
        fakeAsync((fake) {
          SharedPreferences.setMockInitialValues({});
          final controller = TeachController();
          controller.startRound(2);

          // Advance to glow level 3.
          controller.onObjectTapped();
          controller.onObjectTapped();
          controller.onObjectTapped();

          expect(controller.glowLevel, 3);
          expect(controller.roundIndex, 2);
          expect(controller.appState, AppState.teaching);

          // Fire 10 background taps in a row.
          for (int i = 0; i < 10; i++) {
            controller.onBackgroundTapped();
          }

          expect(controller.glowLevel, 3,
              reason: '10 background taps must not change glowLevel');
          expect(controller.roundIndex, 2,
              reason: '10 background taps must not change roundIndex');
          expect(controller.appState, AppState.teaching,
              reason: '10 background taps must not change appState');

          fake.elapse(const Duration(seconds: 31));
          controller.dispose();
        });
      },
    );

    /// Edge case: background tap while sleeping must NOT wake the object or
    /// change appState (wakeup is handled by onWakeUp(), not onBackgroundTapped()).
    test(
      'onBackgroundTapped() while sleeping does not change appState to teaching',
      () {
        fakeAsync((fake) {
          SharedPreferences.setMockInitialValues({});
          final controller = TeachController();
          controller.startRound(0);

          // Trigger sleep by advancing the fake clock past the 30 s idle timer.
          fake.elapse(const Duration(seconds: 31));

          expect(controller.appState, AppState.sleeping,
              reason: 'should be sleeping after 30 s idle');
          expect(controller.isSleeping, isTrue);

          final glowBeforeTap = controller.glowLevel;
          final roundBeforeTap = controller.roundIndex;

          // Background tap while sleeping — the controller returns early.
          controller.onBackgroundTapped();

          // State must remain in sleeping.
          expect(controller.appState, AppState.sleeping,
              reason:
                  'background tap while sleeping must NOT change appState to teaching');
          expect(controller.isSleeping, isTrue,
              reason: 'isSleeping must remain true after background tap');
          expect(controller.glowLevel, glowBeforeTap,
              reason: 'glowLevel must not change during sleep background tap');
          expect(controller.roundIndex, roundBeforeTap,
              reason: 'roundIndex must not change during sleep background tap');

          controller.dispose();
        });
      },
    );
  });
}
