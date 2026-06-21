// twinkle_upper_half_test.dart
//
// Property 1: Twinkle stays in the upper half of the viewport
//
// **Validates: Requirements 1.2**
//
// For 100 random viewport heights in [400, 1200] px, verifies that the
// rendered center y-coordinate of TwinkleWidget is less than height * 0.5.
//
// Strategy:
//   - Wrap TwinkleWidget in an Align(alignment: Alignment.topCenter) inside
//     a full-viewport Stack, mirroring the intended layout from task 4.2:
//     "Constrain widget to 120×120 dp; position in top 50% of viewport."
//   - Use tester.binding.setSurfaceSize(Size(800, height)) to set viewport.
//   - Use tester.getCenter(find.byType(TwinkleWidget)) to read rendered center.
//   - Assert center.dy < height * 0.5.
//
// Seed: Random(42) for deterministic reproducibility.
// Iterations: 100.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprout_teach/widgets/twinkle_widget.dart';

void main() {
  group('Property 1: TwinkleWidget stays in the upper half of the viewport', () {
    /// **Validates: Requirements 1.2**
    ///
    /// For 100 random viewport heights drawn from [400, 1200] px, the center
    /// y-coordinate of TwinkleWidget must satisfy:
    ///   center.dy < height * 0.5
    testWidgets(
      'center.dy < height * 0.5 for 100 random viewport heights '
      '(seed 42, heights in [400, 1200])',
      (WidgetTester tester) async {
        final rng = Random(42);
        const iterations = 100;
        const viewportWidth = 800.0;

        // Track failures for a comprehensive report.
        final failures = <String>[];

        for (int i = 0; i < iterations; i++) {
          // Draw a random height in [400, 1200] (inclusive).
          // nextInt(801) gives [0, 800]; adding 400 gives [400, 1200].
          final height = 400.0 + rng.nextInt(801);

          // Set the test surface to the target viewport size.
          await tester.binding.setSurfaceSize(Size(viewportWidth, height));

          // Render TwinkleWidget positioned in the top half:
          // Align(topCenter) inside a full-viewport SizedBox mirrors the
          // requirement that Twinkle lives in the upper 50% of the screen.
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                backgroundColor: Colors.transparent,
                body: SizedBox(
                  width: viewportWidth,
                  height: height,
                  child: Stack(
                    children: [
                      // Position Twinkle at top-center — the layout specified
                      // in design task 4.2 and requirement 1.2.
                      Align(
                        alignment: Alignment.topCenter,
                        child: TwinkleWidget(glowLevel: 0),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          // Pump a single frame to settle layout (no animations needed).
          await tester.pump();

          // Locate TwinkleWidget and read its rendered center.
          final finder = find.byType(TwinkleWidget);
          expect(
            finder,
            findsOneWidget,
            reason: 'iteration $i (height=$height): TwinkleWidget not found',
          );

          final Offset center = tester.getCenter(finder);

          // Property assertion: center must be in the upper half.
          if (center.dy >= height * 0.5) {
            failures.add(
              'iteration $i: height=$height, center.dy=${center.dy}, '
              'threshold=${height * 0.5} — VIOLATED (center.dy >= height*0.5)',
            );
          }

          // Also assert immediately so the test stops early on first failure
          // (the accumulated list provides context when failures exist).
          expect(
            center.dy,
            lessThan(height * 0.5),
            reason:
                'iteration $i: TwinkleWidget center.dy (${center.dy}) must be '
                'less than height*0.5 (${height * 0.5}) for viewport height $height',
          );
        }

        // Reset surface size back to default after all iterations.
        await tester.binding.setSurfaceSize(null);

        // Report all violations at once if any slipped through.
        if (failures.isNotEmpty) {
          fail(
            'Property 1 violated in ${failures.length}/$iterations cases:\n'
            '${failures.join('\n')}',
          );
        }
      },
    );

    /// Boundary spot-checks for the minimum (400 px) and maximum (1200 px)
    /// viewport heights defined by the property.
    testWidgets(
      'center.dy < height * 0.5 at boundary heights (400 px and 1200 px)',
      (WidgetTester tester) async {
        const boundaries = [400.0, 1200.0];

        for (final height in boundaries) {
          await tester.binding.setSurfaceSize(Size(800.0, height));

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 800.0,
                  height: height,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: TwinkleWidget(glowLevel: 0),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.pump();

          final center = tester.getCenter(find.byType(TwinkleWidget));
          expect(
            center.dy,
            lessThan(height * 0.5),
            reason:
                'Boundary check failed: height=$height, center.dy=${center.dy}',
          );
        }

        await tester.binding.setSurfaceSize(null);
      },
    );
  });
}
