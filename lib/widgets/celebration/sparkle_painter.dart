import 'dart:math';
import 'package:flutter/material.dart';
import '../../constants/colors.dart';

// ── SparkleParticle ────────────────────────────────────────────────────────

/// Immutable data holder for a single sparkle particle.
///
/// All fields are pre-computed at allocation time so that [SparklePainter.paint]
/// never needs to allocate.
class SparkleParticle {
  /// Normalized x position in [0, 1] — multiply by canvas width to get px.
  final double x;

  /// Normalized y position in [0, 1] — multiply by canvas height to get px.
  final double y;

  /// Drawn diameter in logical pixels, in [4, 12].
  final double size;

  /// Normalized animation value at which this particle starts fading, in [0, 1].
  final double startTime;

  /// Base opacity at the moment the particle becomes visible, in [0.5, 1.0].
  final double alpha;

  /// Allocates one particle using [rng] for deterministic randomness.
  SparkleParticle(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        size = 4.0 + rng.nextDouble() * 8.0,   // [4, 12] dp
        startTime = rng.nextDouble(),            // [0, 1]
        alpha = 0.5 + rng.nextDouble() * 0.5;   // [0.5, 1.0]
}

// ── SparklePainter ────────────────────────────────────────────────────────

/// A [CustomPainter] that renders 50 pre-allocated sparkle particles.
///
/// Opacity formula per particle:
/// ```
/// t       = clamp((animationValue - startTime) / (1 - startTime), 0, 1)
/// opacity = (1 - t) * particle.alpha
/// ```
///
/// **No heap allocations inside [paint]** — the [Paint] object is reused
/// across all particles for the entire lifetime of this painter.
///
/// Duration: 2000 ms (driven externally by [AnimationController]).
/// Seed: [Random(42)] ensures deterministic particle layout.
class SparklePainter extends CustomPainter {
  /// Current animation progress in [0.0, 1.0].
  final double animationValue;

  /// Pre-allocated list of exactly 50 particles.
  final List<SparkleParticle> particles;

  // Reused Paint object — never re-created inside paint().
  final Paint _paint = Paint()..style = PaintingStyle.fill;

  SparklePainter({
    required this.animationValue,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      // Particle is invisible before its stagger start time.
      if (animationValue < p.startTime) continue;

      final double denominator = 1.0 - p.startTime;
      final double t = denominator <= 0
          ? 1.0
          : ((animationValue - p.startTime) / denominator).clamp(0.0, 1.0);

      final double opacity = ((1.0 - t) * p.alpha).clamp(0.0, 1.0);
      if (opacity <= 0) continue;

      // Reuse the single Paint — just update the color.
      _paint.color = SproutColors.accentWarm.withValues(alpha: opacity);

      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size * 0.5,
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(SparklePainter old) =>
      old.animationValue != animationValue;
}
