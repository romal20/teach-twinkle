// session_count_monotonic_test.dart
//
// Property 11: Session count increments monotonically on completion
//
// **Validates: Requirements 6.3**
//
// For any initial persisted count N, after `onCelebrationComplete()` is called,
// the value stored in SharedPreferences under `kPrefSessionCount` must equal
// N + 1.
//
// Uses `SharedPreferences.setMockInitialValues` to pre-seed N for each
// iteration. Runs 50 iterations with a seeded RNG (Random(42)) for
// reproducibility.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprout_teach/controllers/teach_controller.dart';

void main() {
  group('Property 11: Session count increments monotonically on completion', () {
    /// **Validates: Requirements 6.3**
    ///
    /// For any initial persisted session count N in [0, 200]:
    ///   - Seed SharedPreferences with {kPrefSessionCount: N}
    ///   - Construct TeachController (which loads N asynchronously)
    ///   - Call onCelebrationComplete()
    ///   - Read SharedPreferences and verify stored value == N + 1
    ///
    /// 50 iterations with Random(42) seed.
    test(
      'SharedPreferences contains N+1 after onCelebrationComplete() '
      '(50 iterations, seed 42)',
      () async {
        final rng = Random(42);
        const iterations = 50;

        for (int iteration = 0; iteration < iterations; iteration++) {
          // Pick a random initial session count N in [0, 200].
          final int n = rng.nextInt(201); // 0..200 inclusive

          // ── Arrange: pre-seed SharedPreferences with N ────────────────
          SharedPreferences.setMockInitialValues({
            kPrefSessionCount: n,
          });

          // Construct the controller. Its constructor calls _loadSessionCount()
          // which is async, so we pump the microtask queue to let it complete.
          final controller = TeachController();
          // Allow the async _loadSessionCount() future to resolve.
          await Future<void>.delayed(Duration.zero);

          // Verify the in-memory count loaded correctly.
          expect(
            controller.sessionCount,
            n,
            reason:
                'iteration $iteration: controller.sessionCount should be $n '
                'after loading from prefs (got ${controller.sessionCount})',
          );

          // ── Act: trigger celebration completion ────────────────────────
          // onCelebrationComplete() increments sessionCount and calls
          // _persistSessionCount(), which is also async.
          controller.onCelebrationComplete();

          // Pump microtask queue so the async prefs.setInt() call completes.
          await Future<void>.delayed(Duration.zero);

          // ── Assert: in-memory value must be N + 1 ────────────────────
          expect(
            controller.sessionCount,
            n + 1,
            reason:
                'iteration $iteration: controller.sessionCount should be '
                '${n + 1} after onCelebrationComplete() (got '
                '${controller.sessionCount})',
          );

          // ── Assert: SharedPreferences must contain N + 1 ─────────────
          final prefs = await SharedPreferences.getInstance();
          final stored = prefs.getInt(kPrefSessionCount);
          expect(
            stored,
            n + 1,
            reason:
                'iteration $iteration: SharedPreferences[$kPrefSessionCount] '
                'should be ${n + 1} after persist (got $stored)',
          );

          // Cleanup: dispose controller to cancel any pending timers.
          controller.dispose();
        }
      },
    );

    /// Boundary: N = 0 (first ever completion).
    test('N=0: first completion stores 1 in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({kPrefSessionCount: 0});

      final controller = TeachController();
      await Future<void>.delayed(Duration.zero);

      controller.onCelebrationComplete();
      await Future<void>.delayed(Duration.zero);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(kPrefSessionCount), 1,
          reason: 'After first celebration, stored count should be 1');

      controller.dispose();
    });

    /// Boundary: starting from a large value to confirm no overflow surprises.
    test('N=999: stores 1000 after completion', () async {
      SharedPreferences.setMockInitialValues({kPrefSessionCount: 999});

      final controller = TeachController();
      await Future<void>.delayed(Duration.zero);

      controller.onCelebrationComplete();
      await Future<void>.delayed(Duration.zero);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(kPrefSessionCount), 1000,
          reason: 'N=999 → should store 1000');

      controller.dispose();
    });

    /// Multiple completions in the same session increment monotonically.
    test('multiple completions in one session each increment by 1', () async {
      SharedPreferences.setMockInitialValues({kPrefSessionCount: 5});

      final controller = TeachController();
      await Future<void>.delayed(Duration.zero);

      for (int call = 1; call <= 3; call++) {
        controller.onCelebrationComplete();
        await Future<void>.delayed(Duration.zero);

        final prefs = await SharedPreferences.getInstance();
        final stored = prefs.getInt(kPrefSessionCount);
        expect(
          stored,
          5 + call,
          reason:
              'After $call call(s) to onCelebrationComplete(), stored should '
              'be ${5 + call}, got $stored',
        );
      }

      controller.dispose();
    });
  });
}
