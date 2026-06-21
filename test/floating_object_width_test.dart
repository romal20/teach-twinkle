// floating_object_width_test.dart
//
// Property 3: Object occupies 30–60% of screen width
//
// **Validates: Requirements 2.4**
//
// For any screen width W in [320, 1280], the rendered width of the
// FloatingObjectWidget SHALL be in [W × 0.30, W × 0.60].
//
// Runs for 10 representative widths:
//   [320, 375, 414, 600, 768, 800, 960, 1024, 1200, 1280]

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprout_teach/widgets/floating_object_widget.dart';

void main() {
  // The 10 representative viewport widths specified by the task.
  const List<double> testWidths = [
    320,
    375,
    414,
    600,
    768,
    800,
    960,
    1024,
    1200,
    1280,
  ];

  group(
    'Property 3: FloatingObjectWidget occupies 30–60% of screen width',
    () {
      /// **Validates: Requirements 2.4**
      ///
      /// For each representative viewport width W, the FloatingObjectWidget's
      /// rendered width must be within [W × 0.30, W × 0.60].
      for (final viewportWidth in testWidths) {
        testWidgets(
          'width=${viewportWidth.toInt()}px — object width in '
          '[${(viewportWidth * 0.30).toStringAsFixed(1)}, '
          '${(viewportWidth * 0.60).toStringAsFixed(1)}]',
          (WidgetTester tester) async {
            // Set the simulated surface size to the target viewport width.
            // Height is fixed at 800 px (representative mobile/tablet height).
            await tester.binding.setSurfaceSize(
              Size(viewportWidth, 800),
            );
            addTearDown(() async {
              // Restore the default surface size after each test.
              await tester.binding.setSurfaceSize(null);
            });

            // Pump the FloatingObjectWidget inside a MaterialApp so that
            // directionality, media query, and theme are properly set up.
            // We wrap it in a SizedBox that fills the entire surface so that
            // LayoutBuilder inside FloatingObjectWidget sees the full width.
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: SizedBox.expand(
                    child: FloatingObjectWidget(
                      // Use the apple image asset. In the test environment
                      // the image will fail to decode, but the Image widget
                      // still respects the explicit `width` parameter for
                      // layout purposes, giving us the correct render size.
                      assetPath: 'assets/images/obj_apple.png',
                      onTapped: () {},
                    ),
                  ),
                ),
              ),
            );

            // The float-up animation takes 1500 ms. pumpAndSettle waits for
            // all animations and microtasks to complete before we measure.
            await tester.pumpAndSettle(
              const Duration(seconds: 3),
            );

            // FloatingObjectWidget wraps the Image in a SizedBox(width: W*0.40)
            // which is the authoritative constrained size for the object.
            // We find SizedBox widgets that are children of the
            // FloatingObjectWidget and pick the one that is NOT expand-sized
            // (i.e., not SizedBox.expand).
            final floatingFinder = find.byType(FloatingObjectWidget);
            expect(
              floatingFinder,
              findsOneWidget,
              reason:
                  'Expected FloatingObjectWidget at viewport '
                  'width=${viewportWidth.toInt()}px',
            );

            // Descend into the FloatingObjectWidget subtree and find the
            // first SizedBox whose width is finite and less than the full
            // viewport width.  That SizedBox is the width-constraining
            // wrapper placed around Image.asset in the widget's build method.
            final sizedBoxFinder = find.descendant(
              of: floatingFinder,
              matching: find.byType(SizedBox),
            );

            // There may be several SizedBox widgets (Semantics may inject
            // some); find the one with the expected constrained width.
            SizedBox? constrainingSizedBox;
            for (final element in sizedBoxFinder.evaluate()) {
              final widget = element.widget as SizedBox;
              if (widget.width != null &&
                  widget.width!.isFinite &&
                  widget.width! < viewportWidth) {
                constrainingSizedBox = widget;
                break;
              }
            }

            expect(
              constrainingSizedBox,
              isNotNull,
              reason:
                  'Could not find a constraining SizedBox inside '
                  'FloatingObjectWidget at viewport '
                  'width=${viewportWidth.toInt()}px',
            );

            final double renderedWidth = constrainingSizedBox!.width!;

            final double minExpected = viewportWidth * 0.30;
            final double maxExpected = viewportWidth * 0.60;

            expect(
              renderedWidth,
              greaterThanOrEqualTo(minExpected),
              reason:
                  'viewport=${viewportWidth.toInt()}px: '
                  'rendered width $renderedWidth < min $minExpected '
                  '(30% of viewport)',
            );

            expect(
              renderedWidth,
              lessThanOrEqualTo(maxExpected),
              reason:
                  'viewport=${viewportWidth.toInt()}px: '
                  'rendered width $renderedWidth > max $maxExpected '
                  '(60% of viewport)',
            );
          },
        );
      }
    },
  );
}
