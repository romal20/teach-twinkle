import 'dart:math';
import 'package:flutter/material.dart';

/// Bright, cheerful day-sky background for the redesigned preschool UI.
/// Features animated floating clouds and soft gradient sky.
class PlayfulBackground extends StatefulWidget {
  final Widget child;

  const PlayfulBackground({super.key, required this.child});

  @override
  State<PlayfulBackground> createState() => _PlayfulBackgroundState();
}

class _PlayfulBackgroundState extends State<PlayfulBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _driftController;

  @override
  void initState() {
    super.initState();
    _driftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _driftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _driftController,
      builder: (context, child) {
        return CustomPaint(
          painter: _PlayfulBgPainter(_driftController.value),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _PlayfulBgPainter extends CustomPainter {
  final double driftValue;

  _PlayfulBgPainter(this.driftValue);

  @override
  void paint(Canvas canvas, Size size) {
    // ── Sky gradient (top blue → bottom warm yellow) ────────────────────────
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF87CEEB), // sky blue
          Color(0xFFB3E5FC), // lighter blue
          Color(0xFFE1F5FE), // very light
          Color(0xFFFFF9C4), // warm yellow near horizon
        ],
        stops: [0.0, 0.35, 0.70, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // ── Rolling green hills at bottom ──────────────────────────────────────
    _drawHills(canvas, size);

    // ── Clouds ────────────────────────────────────────────────────────────
    _drawCloud(
      canvas,
      size,
      Offset(size.width * (0.12 + driftValue * 0.06), size.height * 0.12),
      80,
    );
    _drawCloud(
      canvas,
      size,
      Offset(size.width * (0.62 - driftValue * 0.04), size.height * 0.08),
      110,
    );
    _drawCloud(
      canvas,
      size,
      Offset(size.width * (0.82 + driftValue * 0.03), size.height * 0.20),
      70,
    );

    // ── Sun ───────────────────────────────────────────────────────────────
    _drawSun(canvas, size);
  }

  void _drawHills(Canvas canvas, Size size) {
    final hillPaint = Paint()
      ..color = const Color(0xFF81C784)
      ..style = PaintingStyle.fill;
    final highlightPaint = Paint()
      ..color = const Color(0xFFA5D6A7)
      ..style = PaintingStyle.fill;

    // Back hill
    final backPath = Path();
    backPath.moveTo(0, size.height);
    backPath.lineTo(0, size.height * 0.82);
    backPath.quadraticBezierTo(
      size.width * 0.25, size.height * 0.68,
      size.width * 0.5, size.height * 0.78,
    );
    backPath.quadraticBezierTo(
      size.width * 0.75, size.height * 0.88,
      size.width, size.height * 0.72,
    );
    backPath.lineTo(size.width, size.height);
    backPath.close();
    canvas.drawPath(backPath, highlightPaint);

    // Front hill
    final frontPath = Path();
    frontPath.moveTo(0, size.height);
    frontPath.lineTo(0, size.height * 0.88);
    frontPath.quadraticBezierTo(
      size.width * 0.3, size.height * 0.76,
      size.width * 0.55, size.height * 0.84,
    );
    frontPath.quadraticBezierTo(
      size.width * 0.78, size.height * 0.92,
      size.width, size.height * 0.82,
    );
    frontPath.lineTo(size.width, size.height);
    frontPath.close();
    canvas.drawPath(frontPath, hillPaint);
  }

  void _drawCloud(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(230)
      ..style = PaintingStyle.fill;
    final shadowPaint = Paint()
      ..color = Colors.white.withAlpha(80)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    // Shadow
    canvas.drawCircle(center.translate(4, 6), scale * 0.38, shadowPaint);

    // Main cloud puffs
    canvas.drawCircle(center, scale * 0.38, paint);
    canvas.drawCircle(center.translate(-scale * 0.32, scale * 0.1), scale * 0.28, paint);
    canvas.drawCircle(center.translate(scale * 0.32, scale * 0.1), scale * 0.28, paint);
    canvas.drawCircle(center.translate(-scale * 0.6, scale * 0.22), scale * 0.2, paint);
    canvas.drawCircle(center.translate(scale * 0.6, scale * 0.22), scale * 0.2, paint);
    // Bottom fill
    final fillPaint = Paint()..color = Colors.white.withAlpha(230);
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - scale * 0.65,
        center.dy,
        scale * 1.3,
        scale * 0.3,
      ),
      fillPaint,
    );
  }

  void _drawSun(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.88, size.height * 0.10);
    const radius = 28.0;

    // Glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFFEB3B).withAlpha(80)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center, radius * 1.5, glowPaint);

    // Sun body
    final sunPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, sunPaint);

    // Rays
    final rayPaint = Paint()
      ..color = const Color(0xFFFFEC02)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      canvas.drawLine(
        center.translate(
          (radius + 5) * cos(angle),
          (radius + 5) * sin(angle),
        ),
        center.translate(
          (radius + 14) * cos(angle),
          (radius + 14) * sin(angle),
        ),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_PlayfulBgPainter old) => old.driftValue != driftValue;
}
