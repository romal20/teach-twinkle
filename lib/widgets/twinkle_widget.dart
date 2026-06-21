import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Twinkle — the emotional star at the heart of the experience.
///
/// Lottie state mapping (per spec):
///   happy_twinkle_star.json  → idle, welcome, listening (all normal states)
///   star_with_hearteyes.json → correct answer, celebration, star earned, completion
///   sad_star.json            → inactivity timeout only (gentle sleepy reminder)
///
/// twinkle_star.json is a placeholder — skipped entirely.
///
/// If Lottie fails for any asset: falls back to animated CustomPaint star
/// (never blank, never grey).
///
/// Flutter-layer animations (always active, independent of Lottie):
///   Float   — gentle up/down 2.2s
///   Breathe — scale 1.0→1.08 2.8s
///   Glow    — pulsing halo brightens with glowLevel
///   Celebrate — scale 1.25 + rotation burst, 420ms
///   Sparkle — 10 star particles, 800ms
class TwinkleWidget extends StatefulWidget {
  final int glowLevel;
  final bool isSleeping;
  final bool isDrowsy;
  final bool isCelebrating;
  final bool isCompletion;
  final double size;

  const TwinkleWidget({
    super.key,
    this.glowLevel = 0,
    this.isSleeping = false,
    this.isDrowsy = false,
    this.isCelebrating = false,
    this.isCompletion = false,
    this.size = 160,
  });

  @override
  State<TwinkleWidget> createState() => TwinkleWidgetState();
}

class TwinkleWidgetState extends State<TwinkleWidget>
    with TickerProviderStateMixin {
  // Flutter-layer animations
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;
  late AnimationController _breatheCtrl;
  late Animation<double> _breatheAnim;
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;
  late AnimationController _blinkCtrl;
  late Animation<double> _blinkAnim;
  late AnimationController _celebCtrl;
  late Animation<double> _celebScale;
  late Animation<double> _celebRotate;
  late AnimationController _sparkleCtrl;

  bool _showHeartEyes = false; // brief heart-eyes state on tap
  final Set<String> _failed = {};

  // Only these 3 are real Lottie files
  static const _assetHappy  = 'assets/lottie/happy_twinkle_star.json';
  static const _assetHeart  = 'assets/lottie/star_with_hearteyes.json';
  static const _assetSad    = 'assets/lottie/sad_star.json';

  @override
  void initState() {
    super.initState();

    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -8.0, end: 8.0).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _breatheCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2800))
      ..repeat(reverse: true);
    _breatheAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
        CurvedAnimation(parent: _breatheCtrl, curve: Curves.easeInOut));

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _blinkCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _blinkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_blinkCtrl);
    _scheduleBlink();

    _celebCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420));
    _celebScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _celebCtrl, curve: Curves.easeInOut));
    _celebRotate = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.08), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.08, end: 0.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _celebCtrl, curve: Curves.easeInOut));

    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
  }

  void _scheduleBlink() {
    if (!mounted) return;
    Future.delayed(Duration(milliseconds: 2000 + Random().nextInt(3000)), () {
      if (!mounted || widget.isSleeping || widget.isDrowsy) return;
      _blinkCtrl.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 90), () {
          if (mounted) _blinkCtrl.reverse().then((_) => _scheduleBlink());
        });
      });
    });
  }

  void playCelebration() {
    if (!mounted) return;
    _celebCtrl.forward(from: 0);
    setState(() => _showHeartEyes = true);
    _sparkleCtrl.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _showHeartEyes = false);
        _sparkleCtrl.reset();
      }
    });
  }

  @override
  void didUpdateWidget(TwinkleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCelebrating && !oldWidget.isCelebrating) playCelebration();

    final nowSlow = widget.isSleeping || widget.isDrowsy;
    final wasSlow = oldWidget.isSleeping || oldWidget.isDrowsy;
    if (nowSlow && !wasSlow) {
      _floatCtrl.duration = const Duration(milliseconds: 4200);
    } else if (!nowSlow && wasSlow) {
      _floatCtrl.duration = const Duration(milliseconds: 2200);
      if (!_floatCtrl.isAnimating) _floatCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _breatheCtrl.dispose();
    _glowCtrl.dispose();
    _blinkCtrl.dispose();
    _celebCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  // ── Asset selection ────────────────────────────────────────────────────────

  /// Returns the Lottie asset path for the current state per spec:
  ///   happy_twinkle_star → idle / welcome / listening
  ///   star_with_hearteyes→ correct / celebration / completion
  ///   sad_star           → inactivity/drowsy/sleeping only
  String get _currentAsset {
    if (widget.isCompletion || _showHeartEyes) return _assetHeart;
    if (widget.isSleeping || widget.isDrowsy) return _assetSad;
    return _assetHappy; // idle, welcome, listening — all normal states
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _floatAnim, _breatheAnim, _glowAnim,
        _blinkAnim, _celebCtrl, _sparkleCtrl,
      ]),
      builder: (_, __) {
        final slow    = widget.isSleeping || widget.isDrowsy;
        final float   = slow ? _floatAnim.value * 0.3 : _floatAnim.value;
        final breathe = widget.isSleeping ? 1.0 : _breatheAnim.value;
        final cs = _celebCtrl.isAnimating ? _celebScale.value  : 1.0;
        final cr = _celebCtrl.isAnimating ? _celebRotate.value : 0.0;
        final opacity = widget.isSleeping ? 0.65
            : widget.isDrowsy ? 0.82 : 1.0;
        final glowI = widget.isDrowsy ? 0.15
            : (widget.glowLevel / 5.0) * _glowAnim.value;

        return Transform.translate(
          offset: Offset(0, float),
          child: AnimatedOpacity(
            opacity: opacity,
            duration: const Duration(milliseconds: 700),
            child: Transform.rotate(
              angle: cr,
              child: Transform.scale(
                scale: breathe * cs,
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildGlow(glowI),
                      _buildCharacter(),
                      if (_sparkleCtrl.value > 0)
                        CustomPaint(
                          size: Size(widget.size, widget.size),
                          painter: _SparklePainter(
                              progress: _sparkleCtrl.value),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlow(double intensity) {
    final color = Color.lerp(
        const Color(0xFFFFF9C4), const Color(0xFFFFD700), intensity)!;
    return Container(
      width: widget.size * 1.15,
      height: widget.size * 1.15,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withAlpha((130 * (0.35 + intensity * 0.65)).round()),
            blurRadius: 18.0 + intensity * 38.0,
            spreadRadius: 3 + intensity * 9,
          ),
        ],
      ),
    );
  }

  Widget _buildCharacter() {
    final asset = _currentAsset;
    if (_failed.contains(asset)) return _buildFallback();

    return Lottie.asset(
      asset,
      key: ValueKey(asset),
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      repeat: true,
      errorBuilder: (_, error, __) {
        debugPrint('TwinkleWidget: Lottie failed [$asset] — $error');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _failed.add(asset));
        });
        return _buildFallback();
      },
    );
  }

  Widget _buildFallback() {
    final glowI = widget.glowLevel / 5.0;
    final sleeping = widget.isSleeping || widget.isDrowsy;
    final heartEyes = widget.isCompletion || _showHeartEyes;

    return AnimatedBuilder(
      animation: Listenable.merge([_blinkAnim, _glowAnim]),
      builder: (_, __) => CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _TwinkleFallbackPainter(
          glowIntensity: glowI,
          blinkValue: _blinkAnim.value,
          isSleeping: sleeping,
          isHeartEyes: heartEyes,
          glowPulse: _glowAnim.value,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Fallback star painter — animated, expressive, never grey
// ─────────────────────────────────────────────────────────────────────────────

class _TwinkleFallbackPainter extends CustomPainter {
  final double glowIntensity;
  final double blinkValue;
  final bool isSleeping;
  final bool isHeartEyes;
  final double glowPulse;

  const _TwinkleFallbackPainter({
    required this.glowIntensity,
    required this.blinkValue,
    required this.isSleeping,
    required this.isHeartEyes,
    required this.glowPulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;

    // Star colour: warm yellow → bright gold with glow level
    final starColor = Color.lerp(
        const Color(0xFFFFF176), const Color(0xFFFFD700), glowIntensity)!;

    // Outer glow halo (pulses)
    canvas.drawCircle(Offset(cx, cy), r * (1.15 + glowPulse * 0.08),
        Paint()
          ..color = starColor.withAlpha((60 + glowIntensity * 100).round())
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.75));

    // Star body
    _star(canvas, Paint()..color = starColor, Offset(cx, cy), r, r * 0.42);

    // Outline
    _star(canvas,
        Paint()
          ..color = const Color(0xFFE65100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.065
          ..strokeJoin = StrokeJoin.round,
        Offset(cx, cy), r, r * 0.42);

    // Shine
    canvas.drawCircle(Offset(cx - r * 0.18, cy - r * 0.26), r * 0.14,
        Paint()
          ..color = Colors.white.withAlpha(170)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));

    // Eyes — heart, sleep, or normal
    if (isHeartEyes) {
      _heartEyes(canvas, cx, cy, r);
    } else if (isSleeping) {
      _sleepEyes(canvas, cx, cy, r);
    } else {
      _normalEyes(canvas, cx, cy, r, blinkValue);
    }

    // Smile — big grin when heart-eyes, neutral line when sleeping
    _smile(canvas, cx, cy, r, isSleeping: isSleeping, big: isHeartEyes);

    // Rosy cheeks
    final cheek = Paint()
      ..color = const Color(0xFFFF8A65).withAlpha(isHeartEyes ? 160 : 110)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(
        Offset(cx - r * 0.30, cy + r * 0.10), r * 0.14, cheek);
    canvas.drawCircle(
        Offset(cx + r * 0.30, cy + r * 0.10), r * 0.14, cheek);
  }

  void _star(Canvas canvas, Paint p, Offset c, double outer, double inner) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final oa = -pi / 2 + i * (2 * pi / 5);
      final ia = oa + pi / 5;
      final px = c.dx + outer * cos(oa), py = c.dy + outer * sin(oa);
      if (i == 0) path.moveTo(px, py); else path.lineTo(px, py);
      path.lineTo(c.dx + inner * cos(ia), c.dy + inner * sin(ia));
    }
    path.close();
    canvas.drawPath(path, p);
  }

  void _normalEyes(Canvas canvas, double cx, double cy, double r, double blink) {
    final ey = cy - r * 0.07;
    final sp = r * 0.27;
    final rx = r * 0.09;
    final ry = rx * (1.0 - blink * 0.93);
    final p = Paint()..color = const Color(0xFF3E2723);
    for (final dx in [-sp, sp]) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx + dx, ey), width: rx * 2, height: ry * 2),
          p);
      if (ry > 1.5) {
        canvas.drawCircle(Offset(cx + dx + rx * 0.3, ey - ry * 0.3),
            rx * 0.3, Paint()..color = Colors.white);
      }
    }
  }

  void _sleepEyes(Canvas canvas, double cx, double cy, double r) {
    final ey = cy - r * 0.07;
    final sp = r * 0.27;
    final rx = r * 0.09;
    final p = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round;
    for (final dx in [-sp, sp]) {
      final path = Path();
      path.moveTo(cx + dx - rx, ey);
      path.quadraticBezierTo(cx + dx, ey - rx * 0.75, cx + dx + rx, ey);
      canvas.drawPath(path, p);
    }
  }

  void _heartEyes(Canvas canvas, double cx, double cy, double r) {
    final ey = cy - r * 0.07;
    final sp = r * 0.27;
    final hs = r * 0.13; // heart size
    for (final dx in [-sp, sp]) {
      _drawHeart(canvas, Offset(cx + dx, ey), hs);
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double size) {
    final p = Paint()..color = const Color(0xFFE53935);
    final path = Path();
    path.moveTo(center.dx, center.dy + size * 0.4);
    path.cubicTo(
        center.dx - size, center.dy - size * 0.2,
        center.dx - size, center.dy - size * 0.9,
        center.dx, center.dy - size * 0.4);
    path.cubicTo(
        center.dx + size, center.dy - size * 0.9,
        center.dx + size, center.dy - size * 0.2,
        center.dx, center.dy + size * 0.4);
    canvas.drawPath(path, p);
  }

  void _smile(Canvas canvas, double cx, double cy, double r,
      {required bool isSleeping, required bool big}) {
    final p = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round;
    final path = Path();
    if (isSleeping) {
      path.moveTo(cx - r * 0.18, cy + r * 0.20);
      path.lineTo(cx + r * 0.18, cy + r * 0.20);
    } else if (big) {
      path.moveTo(cx - r * 0.28, cy + r * 0.10);
      path.quadraticBezierTo(cx, cy + r * 0.42, cx + r * 0.28, cy + r * 0.10);
    } else {
      path.moveTo(cx - r * 0.22, cy + r * 0.14);
      path.quadraticBezierTo(cx, cy + r * 0.33, cx + r * 0.22, cy + r * 0.14);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_TwinkleFallbackPainter old) =>
      old.glowIntensity != glowIntensity ||
      old.blinkValue != blinkValue ||
      old.isSleeping != isSleeping ||
      old.isHeartEyes != isHeartEyes ||
      old.glowPulse != glowPulse;
}

// ─────────────────────────────────────────────────────────────────────────────
// Sparkle burst
// ─────────────────────────────────────────────────────────────────────────────

class _SparklePainter extends CustomPainter {
  final double progress;
  static final List<_SP> _pts = List.generate(10, _SP.new);
  final Paint _p = Paint()..style = PaintingStyle.fill;

  _SparklePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final maxR = size.width * 0.62;
    for (final sp in _pts) {
      final t = (progress - sp.delay).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final ease = Curves.easeOut.transform(t);
      _p.color = sp.color.withAlpha(((1.0 - ease) * 230).round());
      final r = maxR * ease;
      final sz = 5.0 + sp.sz * (1.0 - ease * 0.5);
      _miniStar(canvas,
          Offset(cx + r * cos(sp.angle), cy + r * sin(sp.angle)), sz);
    }
  }

  void _miniStar(Canvas canvas, Offset c, double r) {
    final inner = r * 0.4;
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final oa = -pi / 4 + i * (pi / 2);
      final ia = oa + pi / 4;
      final px = c.dx + r * cos(oa), py = c.dy + r * sin(oa);
      if (i == 0) path.moveTo(px, py); else path.lineTo(px, py);
      path.lineTo(c.dx + inner * cos(ia), c.dy + inner * sin(ia));
    }
    path.close();
    canvas.drawPath(path, _p);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.progress != progress;
}

class _SP {
  final double angle, delay, sz;
  final Color color;
  static const _cols = [
    Color(0xFFFFD54F), Color(0xFFFF8A65), Color(0xFF80CBC4),
    Color(0xFFCE93D8), Color(0xFF80DEEA), Color(0xFFA5D6A7),
    Color(0xFFFFCC02), Color(0xFFFF6E6E), Color(0xFF69F0AE), Color(0xFF64B5F6),
  ];
  _SP(int i)
      : angle = i * (2 * pi / 10) - pi / 2,
        delay = i * 0.04,
        sz    = 4.0 + (i % 3) * 2.5,
        color = _cols[i % _cols.length];
}
