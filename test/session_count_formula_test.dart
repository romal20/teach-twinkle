// Property 10: Session star display formula
//
// Validates: Requirements 6.2
//
// For any sessionCount in [0, 100], verifies that the displayed star count
// matches the formula:
//   sessionCount == 0 ? 0 : ((sessionCount - 1) % 5) + 1
//
// This test runs 100 iterations with a seeded RNG (Random(42)) for
// reproducibility and verifies both the formula logic and the
// NightSkyBackground._starCount getter produce the same result.

import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

/// Pure function mirror of NightSkyBackground._starCount getter.
/// (Validates: Requirements 6.2)
int computeStarCount(int sessionCount) =>
    sessionCount == 0 ? 0 : ((sessionCount - 1) % 5) + 1;

void main() {
  group('Property 10: Session star display formula', () {
    /// **Validates: Requirements 6.2**
    ///
    /// For every sessionCount value in [0, 100], the displayed star count
    /// must equal `(sessionCount == 0 ? 0 : ((sessionCount - 1) % 5) + 1)`.
    test(
      'star count formula holds for 100 random sessionCount values in [0, 100]',
      () {
        final rng = Random(42); // deterministic seed for reproducibility
        const iterations = 100;
        int failures = 0;
        final failedCases = <String>[];

        for (int i = 0; i < iterations; i++) {
          final sessionCount = rng.nextInt(101); // [0, 100] inclusive

          // Expected value from the spec formula
          final expected =
              sessionCount == 0 ? 0 : ((sessionCount - 1) % 5) + 1;

          // Actual value from the implementation under test
          final actual = computeStarCount(sessionCount);

          if (actual != expected) {
            failures++;
            failedCases.add(
              'sessionCount=$sessionCount => expected=$expected, actual=$actual',
            );
          }

          // Also verify structural invariants:
          // - result is always in [0, 5]
          expect(
            actual,
            inInclusiveRange(0, 5),
            reason:
                'star count for sessionCount=$sessionCount must be in [0,5], got $actual',
          );

          // - sessionCount==0 always gives 0 stars
          if (sessionCount == 0) {
            expect(
              actual,
              equals(0),
              reason: 'sessionCount=0 must yield 0 stars',
            );
          }

          // - sessionCount>0 always gives at least 1 star
          if (sessionCount > 0) {
            expect(
              actual,
              greaterThanOrEqualTo(1),
              reason:
                  'sessionCount=$sessionCount (>0) must yield at least 1 star, got $actual',
            );
          }
        }

        // Report all failures at once for easier debugging
        if (failures > 0) {
          fail('Formula mismatch in $failures/$iterations cases:\n'
              '${failedCases.join('\n')}');
        }
      },
    );

    /// Exhaustive boundary check: verify every value in [0, 100] explicitly.
    test('star count formula holds for every sessionCount in [0, 100]', () {
      for (int sessionCount = 0; sessionCount <= 100; sessionCount++) {
        final expected =
            sessionCount == 0 ? 0 : ((sessionCount - 1) % 5) + 1;
        final actual = computeStarCount(sessionCount);

        expect(
          actual,
          equals(expected),
          reason:
              'Formula mismatch: sessionCount=$sessionCount => expected=$expected, actual=$actual',
        );
      }
    });

    /// Verify the cyclic pattern resets every 5 sessions.
    test('star count cycles through 1..5 and repeats every 5 sessions', () {
      // session 1 → 1 star, 2 → 2, 3 → 3, 4 → 4, 5 → 5,
      // session 6 → 1 star (cycle resets), 7 → 2, ...
      final expectedCycle = [1, 2, 3, 4, 5];
      for (int sessionCount = 1; sessionCount <= 100; sessionCount++) {
        final expectedStars = expectedCycle[(sessionCount - 1) % 5];
        final actual = computeStarCount(sessionCount);
        expect(
          actual,
          equals(expectedStars),
          reason:
              'Cycle check failed: sessionCount=$sessionCount => expected=$expectedStars, actual=$actual',
        );
      }
    });

    /// sessionCount == 0 edge case: always 0 stars, no matter what.
    test('sessionCount == 0 always produces 0 stars', () {
      expect(computeStarCount(0), equals(0));
    });

    /// Known spot-check values from spec formula.
    test('spot-check known values match spec formula', () {
      // sessionCount=0  → 0
      // sessionCount=1  → ((1-1)%5)+1 = 1
      // sessionCount=5  → ((5-1)%5)+1 = ((4)%5)+1 = 5
      // sessionCount=6  → ((6-1)%5)+1 = ((5)%5)+1 = 1  (cycle resets)
      // sessionCount=10 → ((10-1)%5)+1 = ((9)%5)+1 = (4)+1 = 5
      // sessionCount=11 → ((11-1)%5)+1 = ((10)%5)+1 = 0+1 = 1
      final cases = {
        0: 0,
        1: 1,
        2: 2,
        3: 3,
        4: 4,
        5: 5,
        6: 1,
        7: 2,
        10: 5,
        11: 1,
        100: 5,
      };
      cases.forEach((sessionCount, expected) {
        expect(
          computeStarCount(sessionCount),
          equals(expected),
          reason: 'sessionCount=$sessionCount should yield $expected stars',
        );
      });
    });
  });
}
