import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/teach_object.dart';

/// Renders 5 object icons orbiting a centre point in a 300 × 300 dp [Stack].
///
/// Each icon [i] is phase-offset by `i × (2π / 5)` radians so that the
/// objects are always evenly spaced around the orbit.
///
/// Position formula for icon [i]:
/// ```
/// angle  = animationValue × 2π + i × (2π / 5)
/// offset = Offset(orbitRadius × cos(angle), orbitRadius × sin(angle))
/// ```
///
/// Orbit period: 3000 ms (the [AnimationController] must be configured with
/// `duration: Duration(milliseconds: 3000)` and `repeat()`).
///
/// Requirements: 5.2
class OrbitingObjects extends StatelessWidget {
  /// Normalized looping animation value in [0.0, 1.0].
  ///
  /// Typically driven by a repeating [AnimationController] with
  /// `duration: Duration(milliseconds: 3000)`.
  final double animationValue;

  /// Exactly 5 objects whose asset images are rendered as 48 × 48 dp icons.
  final List<TeachObject> objects;

  /// Distance from the centre of the stack to the centre of each icon (dp).
  /// Defaults to 120 dp.
  final double orbitRadius;

  const OrbitingObjects({
    super.key,
    required this.animationValue,
    required this.objects,
    this.orbitRadius = 120.0,
  });

  @override
  Widget build(BuildContext context) {
    // 300 × 300 dp container large enough to hold the full orbit without
    // clipping (orbit diameter = 2 × 120 = 240 dp; icons are 48 dp wide,
    // so max extent = 240 + 48 = 288 dp < 300 dp).
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(objects.length, (i) {
          final double phaseOffset = i * (2 * pi / objects.length);
          final double angle = animationValue * 2 * pi + phaseOffset;

          return Transform.translate(
            offset: Offset(
              orbitRadius * cos(angle),
              orbitRadius * sin(angle),
            ),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Image.asset(
                objects[i].assetPath,
                width: 48,
                height: 48,
                fit: BoxFit.contain,
              ),
            ),
          );
        }),
      ),
    );
  }
}
