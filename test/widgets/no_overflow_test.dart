// no_overflow_test.dart
//
// Property 2: No horizontal overflow across viewport widths
//
// **Validates: Requirements 1.5**
//
// For viewport widths [320, 375, 414, 768, 1024, 1280], verifies that
// rendering TeachScreen produces no overflow or render exceptions.
//
// Strategy:
//   - Wrap TeachScreen in MaterialApp + ChangeNotifierProvider<TeachController>
//   - Use tester.binding.setSurfaceSize(Size(width, 800)) per viewport width
//   - Pump a single frame (not pumpAndSettle — avoids 30s idle timers)
//   - Assert tester.takeException() returns null (no overflow or render error)
//   - SharedPreferences is mocked via setMockInitialValues({})

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprout_teach/controllers/teach_controller.dart';
import 'package:sprout_teach/screens/game_screen.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Property 2: No horizontal overflow across viewport widths', () {
    /// **Validates: Requirements 1.5**
    ///
    /// At each of the standard mobile/tablet/desktop widths, TeachScreen must
    /// render without throwing overflow or render exceptions.
    testWidgets(
      'TeachScreen renders without overflow at all standard viewport widths',
      (WidgetTester tester) async {
        const viewportWidths = [320.0, 375.0, 414.0, 768.0, 1024.0, 1280.0];
        const viewportHeight = 800.0;

        for (final width in viewportWidths) {
          // Set surface to the target viewport size.
          await tester.binding.setSurfaceSize(Size(width, viewportHeight));
          addTearDown(() async {
            await tester.binding.setSurfaceSize(null);
          });

          // Build the widget tree with required providers.
          await tester.pumpWidget(
            ChangeNotifierProvider(
              create: (_) => TeachController(),
              child: const MaterialApp(
                home: GameScreen(),
              ),
            ),
          );

          // Single frame pump — flushes post-frame callbacks (initState /
          // addPostFrameCallback) without advancing any timers. This avoids
          // triggering the 30-second idle sleep timer.
          await tester.pump(Duration.zero);

          // Pump one more frame to ensure layout is computed.
          await tester.pump();

          // No overflow or render exceptions should be thrown.
          final exception = tester.takeException();
          expect(
            exception,
            isNull,
            reason:
                'TeachScreen threw an exception at viewport width=$width: '
                '$exception',
          );
        }

        // Reset surface size back to default.
        await tester.binding.setSurfaceSize(null);
      },
    );

    /// Boundary check: minimum supported width (320 px — smallest mobile).
    testWidgets(
      'TeachScreen renders without overflow at minimum width (320 px)',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.binding.setSurfaceSize(const Size(320, 800));

        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => TeachController(),
            child: const MaterialApp(
              home: GameScreen(),
            ),
          ),
        );

        await tester.pump(Duration.zero);
        await tester.pump();

        expect(
          tester.takeException(),
          isNull,
          reason: 'TeachScreen must not overflow at 320px wide viewport',
        );

        await tester.binding.setSurfaceSize(null);
      },
    );

    /// Boundary check: maximum supported width (1280 px — desktop).
    testWidgets(
      'TeachScreen renders without overflow at maximum width (1280 px)',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.binding.setSurfaceSize(const Size(1280, 800));

        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => TeachController(),
            child: const MaterialApp(
              home: GameScreen(),
            ),
          ),
        );

        await tester.pump(Duration.zero);
        await tester.pump();

        expect(
          tester.takeException(),
          isNull,
          reason: 'TeachScreen must not overflow at 1280px wide viewport',
        );

        await tester.binding.setSurfaceSize(null);
      },
    );
  });
}
