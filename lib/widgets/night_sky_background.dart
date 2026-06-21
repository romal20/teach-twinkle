import 'dart:math';
import 'package:flutter/material.dart';

/// Twinkle's world — a rich, dark blue night sky with:
/// - Radial gradient (deep navy → midnight blue)
/// - Soft glowing moon
/// - 50 twinkling micro-stars with randomised phase offsets
/// - Gentle aurora shimmer at the horizon
class NightSkyBackground extends StatefulWidget {
  final Widget child;
  const NightSkyBackground({super.key, required this.child});

  @override
  State<NightSkyBackground> createState() => _NightSkyBackgroundState();
}

class _NightSkyBackgroundState extends State<NightSkyBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _twinkleCtrl;

  // Pre-allocate stars so they never reallocate
  static final List<_StarData> _stars = _generateStars();

  static List<_StarData> _generateStars() {
    final rng = Random(7);
    return List.generate(55, (_) => _StarData(rng));
  }

  @override
  void initState() {
    super.initState();
    _twinkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _twinkleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _twinkleCtrl,
      builder: (_, child) => CustomPaint(
        painter: _SkyPainter(_twinkleCtrl.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _SkyPainter extends CustomPainter {
  final double t;
  static final List<_StarData> _stars = _NightSkyBackgroundState._stars;

  const _SkyPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // ── Deep night gradient ──────────────────────────────────────────────────
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -0.4),
        radius: 1.1,
        colors: [
          Color(0xFF1A237E), // deep indigo top
          Color(0xFF0D1B2A), // very dark navy
          Color(0xFF050D17), // near-black at edges
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // ── Aurora shimmer at horizon ────────────────────────────────────────────
    _drawAurora(canvas, size);

    // ── Moon ────────────────────────────────────────────────────────────────
    _drawMoon(canvas, size);

    // ── Stars ────────────────────────────────────────────────────────────────
    for (final star in _stars) {
      final phase = (t + star.phase) % 1.0;
      final opacity = 0.30 + 0.70 * sin(phase * pi);
      final paint = Paint()
        ..color = Color.fromRGBO(255, 255, 255, opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, star.size * 0.6);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  void _drawMoon(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.78, size.height * 0.13);
    const r = 30.0;

    // Outer glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFFF9C4).withAlpha(60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawCircle(center, r * 1.8, glowPaint);

    // Mid glow
    final midGlowPaint = Paint()
      ..color = const Color(0xFFFFF9C4).withAlpha(90)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, r * 1.3, midGlowPaint);

    // Moon body
    final moonPaint = Paint()..color = const Color(0xFFFFF9C4);
    canvas.drawCircle(center, r, moonPaint);

    // Crescent shadow
    final shadowPaint = Paint()..color = const Color(0xFF1A237E);
    canvas.drawCircle(
      center.translate(-r * 0.30, -r * 0.12),
      r * 0.85,
      shadowPaint,
    );
  }

  void _drawAurora(Canvas canvas, Size size) {
    final auroraY = size.height * 0.68;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          const Color(0xFF1A237E).withAlpha(60),
          const Color(0xFF0D47A1).withAlpha(40),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTWH(0, auroraY, size.width, size.height * 0.35),
      );
    canvas.drawRect(
      Rect.fromLTWH(0, auroraY, size.width, size.height * 0.35),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t;
}

class _StarData {
  final double x, y, size, phase;
  _StarData(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble() * 0.75,
        size = 0.8 + rng.nextDouble() * 2.2,
        phase = rng.nextDouble();
}
