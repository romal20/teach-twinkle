import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/teach_objects.dart';
import '../../controllers/teach_controller.dart';
import '../../services/audio_service.dart';
import '../twinkle_widget.dart';
import 'orbiting_objects.dart';
import 'sparkle_painter.dart';

/// Full-screen celebration overlay displayed when
/// `appState == AppState.celebration`.
///
/// Owns four [AnimationController]s that all start simultaneously in
/// [initState]:
///
/// | Controller           | Duration | Loop? | Curve       |
/// |----------------------|----------|-------|-------------|
/// | `_orbitController`   | 3000 ms  | yes   | linear      |
/// | `_sparkleController` | 2000 ms  | no    | —           |
/// | `_riseController`    | 2000 ms  | no    | easeOut     |
/// | `_starburstController` | 600 ms | no    | easeOut     |
///
/// A [Timer] fires after 6000 ms to:
/// 1. Set `_showReplayStar = true` via [setState].
/// 2. Call `onCelebrationComplete()`.
///
/// Audio: `AudioService().playChimeThenVoice` uses
/// `assets/audio/celebration_chime.mp3` → `assets/audio/voice_celebration.mp3`.
///
/// Requirements: 5.1–5.7
class CelebrationOverlay extends StatefulWidget {
  /// Called once the celebration sequence completes (increments session count).
  final VoidCallback onCelebrationComplete;

  /// Called when the replay star is tapped — resets all session state.
  final VoidCallback onReplayTapped;

  /// Current glow level — always 5 when this overlay is shown.
  final int glowLevel;

  const CelebrationOverlay({
    super.key,
    required this.onCelebrationComplete,
    required this.onReplayTapped,
    required this.glowLevel,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  // ── Animation controllers ────────────────────────────────────────────────

  /// Looping orbit controller — 3000 ms per revolution, linear.
  late final AnimationController _orbitController;

  /// Single-pass sparkle fade — 2000 ms.
  late final AnimationController _sparkleController;

  /// Twinkle rise slide — 2000 ms, easeOut.
  late final AnimationController _riseController;

  /// Starburst warm-gold flash — 600 ms, easeOut.
  late final AnimationController _starburstController;

  // ── Derived animations ────────────────────────────────────────────────────

  late final Animation<Offset> _riseAnimation;
  late final Animation<double> _starburstOpacity;

  // ── Sparkle particles (pre-allocated once; never reallocated) ────────────

  /// Exactly 50 pre-allocated [SparkleParticle] objects.
  /// Created with [Random(42)] for deterministic layout across runs.
  late final List<SparkleParticle> _particles;

  // ── Sequence state ────────────────────────────────────────────────────────

  /// Set to `true` after the 6000 ms [Timer] fires.
  bool _showReplayStar = false;

  /// The timer that ends the sequence.
  Timer? _sequenceTimer;

  // ── Constants ─────────────────────────────────────────────────────────────

  static const Duration _sequenceDuration = Duration(milliseconds: 6000);

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    // Pre-allocate sparkle particles (seed 42 = deterministic layout).
    final rng = Random(42);
    _particles = List.generate(50, (_) => SparkleParticle(rng));

    // ── Orbit controller ──────────────────────────────────────────────────
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // ── Sparkle controller ────────────────────────────────────────────────
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // ── Rise controller ───────────────────────────────────────────────────
    _riseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _riseAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1.2),
    ).animate(
      CurvedAnimation(parent: _riseController, curve: Curves.easeOut),
    );

    // ── Starburst controller ──────────────────────────────────────────────
    _starburstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    // Flash in quickly then fades — opacity runs 1.0 → 0.0 via a reverse
    // Tween so the container appears opaque at value=0 and invisible at value=1.
    _starburstOpacity = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(
      CurvedAnimation(parent: _starburstController, curve: Curves.easeOut),
    );

    // ── Start all controllers simultaneously ──────────────────────────────
    _orbitController.repeat();
    _sparkleController.forward();
    _riseController.forward();
    _starburstController.forward();

    // ── Celebration audio (fire-and-forget) ───────────────────────────────
    // Uses celebration_chime.mp3 followed by voice_celebration.mp3.
    _playCelebrationAudio();

    // ── Sequence completion timer (≤ 30 000 ms — fires at 6000 ms) ────────
    _sequenceTimer = Timer(_sequenceDuration, _onSequenceComplete);
  }

  @override
  void dispose() {
    _sequenceTimer?.cancel();
    _orbitController.dispose();
    _sparkleController.dispose();
    _riseController.dispose();
    _starburstController.dispose();
    super.dispose();
  }

  // ── Audio ──────────────────────────────────────────────────────────────────

  /// Plays the celebration chime then the celebration voice line.
  ///
  /// We cannot reuse [AudioService.playChimeThenVoice] directly because that
  /// method hard-codes the regular `chime.mp3`. Instead we replicate the
  /// chime→voice sequence using `celebration_chime.mp3`.
  Future<void> _playCelebrationAudio() async {
    try {
      final audio = AudioService();
      // Stop anything currently playing before starting celebration audio.
      await audio.stopAll();
      // playChimeThenVoice sequences chime → voice using onPlayerComplete.
      // We pass the celebration chime path as the "chime" step by calling
      // playVoiceLine for the chime first, then voice after.
      // To honour the existing AudioService API we use a two-step approach:
      await _playCelebrationChimeThenVoice(audio);
    } catch (e) {
      debugPrint('CelebrationOverlay: audio error: $e');
    }
  }

  Future<void> _playCelebrationChimeThenVoice(AudioService audio) async {
    // Play the celebration chime (treated as a voice line to use its full path).
    await audio.playVoiceLine('assets/audio/celebration_chime.mp3');
    // Wait for it to complete then play the voice line.
    // We use a short fixed delay as a fallback since AudioService exposes
    // playChimeThenVoice (which uses the standard chime). Here we chain manually.
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      await audio.playVoiceLine('assets/audio/voice_celebration.mp3');
    }
  }

  // ── Sequence completion ────────────────────────────────────────────────────

  void _onSequenceComplete() {
    if (!mounted) return;
    setState(() => _showReplayStar = true);
    widget.onCelebrationComplete();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Starburst flash (warm gold fill, fades out over 600 ms) ─────────
        FadeTransition(
          opacity: _starburstOpacity,
          child: Container(color: const Color(0xFFFFD166)),
        ),

        // ── Sparkle particles (CustomPaint, full overlay) ────────────────────
        AnimatedBuilder(
          animation: _sparkleController,
          builder: (_, __) => CustomPaint(
            size: size,
            painter: SparklePainter(
              animationValue: _sparkleController.value,
              particles: _particles,
            ),
          ),
        ),

        // ── Twinkle rise + Orbiting objects (centred) ────────────────────────
        Center(
          child: SlideTransition(
            position: _riseAnimation,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Orbiting object icons (300 × 300 dp container).
                AnimatedBuilder(
                  animation: _orbitController,
                  builder: (_, __) => OrbitingObjects(
                    animationValue: _orbitController.value,
                    objects: kTeachObjects,
                    orbitRadius: 120.0,
                  ),
                ),

                // Twinkle character at full glow in the centre.
                TwinkleWidget(glowLevel: widget.glowLevel),
              ],
            ),
          ),
        ),

        // ── Replay star (shown after sequence completes) ─────────────────────
        if (_showReplayStar)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: Semantics(
                button: true,
                label: 'Replay — tap to play again',
                child: GestureDetector(
                  onTap: _onReplayTapped,
                  behavior: HitTestBehavior.opaque,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 80,
                      minHeight: 80,
                    ),
                    child: const Icon(
                      Icons.star,
                      size: 80,
                      color: Color(0xFFFFD166),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── Replay tap ─────────────────────────────────────────────────────────────

  void _onReplayTapped() {
    // Access controller via Provider (listen: false — fire-and-forget action).
    final controller =
        Provider.of<TeachController>(context, listen: false);
    controller.onReplayTapped();
    // Also call the callback provided by TeachScreen for local widget state reset.
    widget.onReplayTapped();
  }
}
