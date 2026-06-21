import 'dart:math';
import 'package:flutter/material.dart';

/// A cheerful star mascot "Twinkle" drawn with Flutter canvas.
/// Larger, brighter, and more expressive than the legacy version.
class TwinkleMascot extends StatefulWidget {
  final double size;
  final bool animate;
  final bool celebrating;

  const TwinkleMascot({
    super.key,
    this.size = 120,
    this.animate = true,
    this.celebrating = false,
  });

  @override
  State<TwinkleMascot> createState() => _TwinkleMascotState();
}

class _TwinkleMascotState extends State<TwinkleMascot>
    with TickerProviderStateMixin {
  late AnimationController _bounceCtrl;
  late AnimationController _blinkCtrl;
  late AnimationController _celebCtrl;
  late Animation<double> _bounceAnim;
  late Animation<double> _blinkAnim;
  late Animation<double> _celebAnim;

  @override
  void initState() {
    super.initState();

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _bounceAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut),
    );
    if (widget.animate) _bounceCtrl.repeat(reverse: true);

    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 130),
    );
    _blinkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_blinkCtrl);
    _scheduleBlink();

    _celebCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _celebAnim = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _celebCtrl, curve: Curves.elasticOut),
    );
  }

  void _scheduleBlink() {
    if (!mounted) return;
    Future.delayed(Duration(milliseconds: 2500 + Random().nextInt(3000)), () {
      if (!mounted) return;
      _blinkCtrl.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) _blinkCtrl.reverse().then((_) => _scheduleBlink());
        });
      });
    });
  }

  @override
  void didUpdateWidget(TwinkleMascot old) {
    super.didUpdateWidget(old);
    if (widget.celebrating && !old.celebrating) {
      _celebCtrl.forward(from: 0).then((_) => _celebCtrl.reverse());
    }
    if (widget.animate && !old.animate) {
      _bounceCtrl.repeat(reverse: true);
    } else if (!widget.animate && old.animate) {
      _bounceCtrl.stop();
    }
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _blinkCtrl.dispose();
    _celebCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bounceAnim, _blinkAnim, _celebAnim]),
      builder: (context, _) {
        final double bounceOffset = widget.animate ? sin(_bounceAnim.value * pi) * 6 : 0;
        final double scale = widget.celebrating ? _celebAnim.value : 1.0;

        return Transform.translate(
          offset: Offset(0, -bounceOffset),
          child: Transform.scale(
            scale: scale,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _TwinkleMascotPainter(
                  blinkValue: _blinkAnim.value,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TwinkleMascotPainter extends CustomPainter {
  final double blinkValue;

  const _TwinkleMascotPainter({required this.blinkValue});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;

    // ── Soft glow halo ──────────────────────────────────────────────────────
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD54F).withAlpha(100)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6);
    canvas.drawCircle(Offset(cx, cy), r * 1.1, glowPaint);

    // ── 5-pointed star body ─────────────────────────────────────────────────
    final starPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;
    _drawStar(canvas, starPaint, Offset(cx, cy), r, r * 0.42);

    // ── Outline ──────────────────────────────────────────────────────────────
    final outlinePaint = Paint()
      ..color = const Color(0xFFE65100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07
      ..strokeJoin = StrokeJoin.round;
    _drawStar(canvas, outlinePaint, Offset(cx, cy), r, r * 0.42);

    // ── Shine spot ─────────────────────────────────────────────────────────
    final shinePaint = Paint()
      ..color = Colors.white.withAlpha(140)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(cx - r * 0.18, cy - r * 0.28), r * 0.16, shinePaint);

    // ── Eyes ────────────────────────────────────────────────────────────────
    _drawEyes(canvas, cx, cy, r);

    // ── Smile ────────────────────────────────────────────────────────────────
    _drawSmile(canvas, cx, cy, r);

    // ── Rosy cheeks ─────────────────────────────────────────────────────────
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8A65).withAlpha(120)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(cx - r * 0.30, cy + r * 0.08), r * 0.15, cheekPaint);
    canvas.drawCircle(Offset(cx + r * 0.30, cy + r * 0.08), r * 0.15, cheekPaint);
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double outerR, double innerR) {
    const int points = 5;
    const double startAngle = -pi / 2;
    final path = Path();
    for (int i = 0; i < points; i++) {
      final double outer = startAngle + i * (2 * pi / points);
      final double inner = outer + pi / points;
      if (i == 0) {
        path.moveTo(
          center.dx + outerR * cos(outer),
          center.dy + outerR * sin(outer),
        );
      } else {
        path.lineTo(
          center.dx + outerR * cos(outer),
          center.dy + outerR * sin(outer),
        );
      }
      path.lineTo(
        center.dx + innerR * cos(inner),
        center.dy + innerR * sin(inner),
      );
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawEyes(Canvas canvas, double cx, double cy, double r) {
    final eyePaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.fill;

    final eyeY = cy - r * 0.06;
    final spacing = r * 0.28;
    final eyeRx = r * 0.09;
    final eyeRy = eyeRx * (1.0 - blinkValue * 0.92);

    // Left eye
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - spacing, eyeY), width: eyeRx * 2, height: eyeRy * 2),
      eyePaint,
    );
    // Right eye
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + spacing, eyeY), width: eyeRx * 2, height: eyeRy * 2),
      eyePaint,
    );

    // Eye shine
    if (eyeRy > 2) {
      final shinePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(cx - spacing + eyeRx * 0.3, eyeY - eyeRy * 0.3), eyeRx * 0.32, shinePaint);
      canvas.drawCircle(Offset(cx + spacing + eyeRx * 0.3, eyeY - eyeRy * 0.3), eyeRx * 0.32, shinePaint);
    }
  }

  void _drawSmile(Canvas canvas, double cx, double cy, double r) {
    final smilePaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.065
      ..strokeCap = StrokeCap.round;
    final path = Path();
    path.moveTo(cx - r * 0.22, cy + r * 0.14);
    path.quadraticBezierTo(cx, cy + r * 0.32, cx + r * 0.22, cy + r * 0.14);
    canvas.drawPath(path, smilePaint);
  }

  @override
  bool shouldRepaint(_TwinkleMascotPainter old) => old.blinkValue != blinkValue;
}
