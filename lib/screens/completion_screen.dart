import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/teach_controller.dart';
import '../services/tts_service.dart';
import '../widgets/confetti_painter.dart';
import '../widgets/kiddo_button.dart';
import '../widgets/night_sky_background.dart';
import '../widgets/twinkle_widget.dart';

/// Age-appropriate completion screen for ages 3–5.
///
/// Simple, joyful, nothing complex:
///   ⭐ ⭐ ⭐ ⭐ ⭐
///   Twinkle (happy, celebrating)
///   "Twinkle learned 5 things today!"
///   [Teach Twinkle Again] button
///
/// NO badge, NO trophy, NO achievement title, NO rating system.
class CompletionScreen extends StatefulWidget {
  const CompletionScreen({super.key});

  @override
  State<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late AnimationController _starsCtrl;
  late AnimationController _orbitCtrl;
  late Animation<double> _entryFade;
  late Animation<double> _entryScale;
  late Animation<double> _starsScale;

  bool _notified = false;

  @override
  void initState() {
    super.initState();

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _entryFade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));
    _entryScale =
        CurvedAnimation(parent: _entryCtrl, curve: Curves.elasticOut)
            .drive(Tween(begin: 0.5, end: 1.0));

    _starsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _starsScale =
        CurvedAnimation(parent: _starsCtrl, curve: Curves.elasticOut)
            .drive(Tween(begin: 0.3, end: 1.0));

    _orbitCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3200))
      ..repeat();

    _entryCtrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 200),
          () { if (mounted) _starsCtrl.forward(); });
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!_notified && mounted) {
        _notified = true;
        Provider.of<TeachController>(context, listen: false)
            .onCompletionShown();
      }
    });

    Future.delayed(const Duration(milliseconds: 800),
        () { if (mounted) TtsService.instance.speakCompletion(); });
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    _entryCtrl.dispose();
    _starsCtrl.dispose();
    _orbitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TeachController>(
      builder: (_, ctrl, __) {
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              NightSkyBackground(child: const SizedBox.expand()),
              const ConfettiWidget(),

              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    final isWide = w >= 700;
                    final hPad = w < 500 ? 28.0 : w < 900 ? 60.0 : 120.0;
                    final twinkleSize = w < 500 ? 160.0
                        : w < 900 ? 200.0 : 240.0;
                    final starIconSize = w < 500 ? 48.0
                        : w < 900 ? 56.0 : 64.0;

                    return FadeTransition(
                      opacity: _entryFade,
                      // NO SingleChildScrollView — fixed Column, no scroll
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: isWide
                            ? _buildWide(ctrl, w, h, twinkleSize, starIconSize)
                            : _buildNarrow(
                                ctrl, w, h, twinkleSize, starIconSize),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Narrow (mobile/tablet) — vertical ────────────────────────────────────

  Widget _buildNarrow(TeachController ctrl, double w, double h,
      double twinkleSize, double starIconSize) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 5 stars
        ScaleTransition(
          scale: _starsScale,
          child: _buildStarRow(starIconSize),
        ),

        // Twinkle celebrating with orbiting stars
        ScaleTransition(
          scale: _entryScale,
          child: _buildTwinkleOrbit(twinkleSize),
        ),

        // Simple message
        _buildMessage(),

        // Single button
        KiddoButton(
          label: 'Teach Twinkle Again!',
          emoji: '⭐',
          color: const Color(0xFFFF7043),
          shadowColor: const Color(0xFFBF360C),
          fontSize: w < 400 ? 20 : 22,
          horizontalPadding: 28,
          verticalPadding: 16,
          onTap: ctrl.onReplayTapped,
        ),
      ],
    );
  }

  // ── Wide (desktop) — split ────────────────────────────────────────────────

  Widget _buildWide(TeachController ctrl, double w, double h,
      double twinkleSize, double starIconSize) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: Twinkle
        ScaleTransition(
          scale: _entryScale,
          child: _buildTwinkleOrbit(twinkleSize),
        ),

        // Right: stars + message + button
        SizedBox(
          width: (w / 2).clamp(200, 400),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _starsScale,
                child: _buildStarRow(starIconSize),
              ),
              const SizedBox(height: 24),
              _buildMessage(),
              const SizedBox(height: 32),
              KiddoButton(
                label: 'Teach Twinkle Again!',
                emoji: '⭐',
                color: const Color(0xFFFF7043),
                shadowColor: const Color(0xFFBF360C),
                fontSize: 22,
                horizontalPadding: 28,
                verticalPadding: 16,
                onTap: ctrl.onReplayTapped,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Sub-widgets ───────────────────────────────────────────────────────────

  Widget _buildStarRow(double starSize) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Icon(Icons.star_rounded,
            color: const Color(0xFFFFD54F),
            size: starSize,
            shadows: const [
              Shadow(color: Color(0xFFFF8F00), blurRadius: 12)
            ]),
      )),
    );
  }

  Widget _buildTwinkleOrbit(double twinkleSize) {
    const double orbitR = 95;
    final sz = twinkleSize + orbitR * 2;
    const colors = [
      Color(0xFFFFD54F), Color(0xFFFF8A65),
      Color(0xFF80CBC4), Color(0xFFCE93D8), Color(0xFF80DEEA),
    ];
    return SizedBox(
      width: sz.clamp(200, 360),
      height: sz.clamp(200, 360),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _orbitCtrl,
            builder: (_, __) => SizedBox(
              width: sz,
              height: sz,
              child: Stack(
                alignment: Alignment.center,
                children: List.generate(5, (i) {
                  final angle =
                      _orbitCtrl.value * 2 * pi + i * (2 * pi / 5);
                  return Transform.translate(
                    offset: Offset(orbitR * cos(angle), orbitR * sin(angle)),
                    child: Icon(Icons.star_rounded,
                        color: colors[i], size: 20,
                        shadows: [Shadow(
                            color: colors[i].withAlpha(180),
                            blurRadius: 8)]),
                  );
                }),
              ),
            ),
          ),
          TwinkleWidget(
              glowLevel: 5,
              isCelebrating: true,
              isCompletion: true,
              size: twinkleSize),
        ],
      ),
    );
  }

  Widget _buildMessage() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFFFFF9C4).withAlpha(100), width: 1.5),
      ),
      child: const Text(
        'Twinkle learned\n5 things today! 🎉',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFFF9C4),
          height: 1.4,
        ),
      ),
    );
  }
}
