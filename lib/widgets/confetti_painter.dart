import 'dart:math';
import 'package:flutter/material.dart';

/// A CustomPainter that renders falling confetti pieces.
class ConfettiPainter extends CustomPainter {
  final double animationValue; // 0.0 → 1.0 (looping)
  final List<ConfettiPiece> pieces;

  static final Paint _paint = Paint()..style = PaintingStyle.fill;

  const ConfettiPainter({
    required this.animationValue,
    required this.pieces,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in pieces) {
      // Each piece starts at a staggered time
      final t = ((animationValue + piece.startOffset) % 1.0);

      final double x = piece.x * size.width + sin(t * 2 * pi * piece.wobble) * 20;
      final double y = t * (size.height + 60) - 30;

      if (y < -30 || y > size.height + 30) continue;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 4 * pi * piece.spinDir);

      _paint.color = piece.color.withAlpha((220 * (1.0 - (t * 0.5).clamp(0, 1))).round());

      // Draw as a small rectangle / diamond
      if (piece.shape == 0) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: piece.size, height: piece.size * 0.6),
          _paint,
        );
      } else {
        final path = Path();
        path.moveTo(0, -piece.size * 0.5);
        path.lineTo(piece.size * 0.35, 0);
        path.lineTo(0, piece.size * 0.5);
        path.lineTo(-piece.size * 0.35, 0);
        path.close();
        canvas.drawPath(path, _paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.animationValue != animationValue;
}

class ConfettiPiece {
  final double x;
  final double startOffset;
  final double size;
  final double wobble;
  final double spinDir;
  final Color color;
  final int shape; // 0 = rect, 1 = diamond

  static const List<Color> _colors = [
    Color(0xFFFF5252), // red
    Color(0xFFFFD740), // yellow
    Color(0xFF69F0AE), // green
    Color(0xFF40C4FF), // blue
    Color(0xFFFF4081), // pink
    Color(0xFFE040FB), // purple
    Color(0xFFFF6D00), // orange
    Color(0xFF00E5FF), // cyan
  ];

  ConfettiPiece(Random rng)
      : x = rng.nextDouble(),
        startOffset = rng.nextDouble(),
        size = 8 + rng.nextDouble() * 10,
        wobble = 0.5 + rng.nextDouble() * 1.5,
        spinDir = rng.nextBool() ? 1.0 : -1.0,
        color = _colors[rng.nextInt(_colors.length)],
        shape = rng.nextInt(2);

  static List<ConfettiPiece> generate(int count, {int seed = 42}) {
    final rng = Random(seed);
    return List.generate(count, (_) => ConfettiPiece(rng));
  }
}

/// Animated confetti widget.
class ConfettiWidget extends StatefulWidget {
  const ConfettiWidget({super.key});

  @override
  State<ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<ConfettiWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _pieces = ConfettiPiece.generate(60);
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => CustomPaint(
        painter: ConfettiPainter(
          animationValue: _ctrl.value,
          pieces: _pieces,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
