import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/durations.dart';
import '../controllers/teach_controller.dart';
import '../models/app_state.dart';
import '../models/teach_object.dart';
import '../services/analytics_service.dart';
import '../services/tts_service.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/night_sky_background.dart';
import '../widgets/object_card.dart';
import '../widgets/star_progress_bar.dart';
import '../widgets/twinkle_widget.dart';

/// Main gameplay screen.
///
/// Root cause of scrollbar: previous version used SingleChildScrollView +
/// ConstrainedBox with minHeight fighting Expanded. Fixed by using a proper
/// Column with Expanded for the card section — no nested scrollable needed.
///
/// Web layout: LayoutBuilder with 3 breakpoints. On wide screens Twinkle and
/// the card sit side-by-side in a Row instead of a narrow centred column.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<TwinkleWidgetState> _twinkleKey = GlobalKey();
  final GlobalKey<ObjectCardState> _cardKey = GlobalKey();

  // Card brightness flash on tap — subtle, no flying
  late AnimationController _cardFlashCtrl;
  late Animation<double> _cardFlash;

  // Interaction lock: true while TTS is speaking
  bool _audioLocked = false;
  // Visual tapped state for card glow
  bool _tapped = false;
  bool _mascotCelebrating = false;
  bool _showSleepOverlay = false;
  bool _drowsy = false;
  Timer? _drowsyTimer;
  int _generation = 0;

  @override
  void initState() {
    super.initState();

    _cardFlashCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _cardFlash = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.85), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _cardFlashCtrl, curve: Curves.easeInOut));

    WidgetsBinding.instance
        .addPostFrameCallback((_) => _resetDrowsyTimer());
  }

  @override
  void dispose() {
    _cardFlashCtrl.dispose();
    _drowsyTimer?.cancel();
    TtsService.instance.stop();
    super.dispose();
  }

  void _resetDrowsyTimer() {
    _drowsyTimer?.cancel();
    if (_drowsy && mounted) setState(() => _drowsy = false);
    _drowsyTimer = Timer(const Duration(seconds: 20),
        () { if (mounted) setState(() => _drowsy = true); });
  }

  // ── Object tapped ─────────────────────────────────────────────────────────

  void _onObjectTapped() {
    // Block if: already tapped this round, audio playing, or wrong state
    if (_tapped || _audioLocked) return;
    final ctrl = Provider.of<TeachController>(context, listen: false);
    if (ctrl.appState != AppState.teaching || ctrl.isSleeping) return;

    final TeachObject obj = ctrl.currentObject;
    _resetDrowsyTimer();

    // Lock immediately
    setState(() {
      _tapped = true;
      _audioLocked = true;
      _mascotCelebrating = true;
    });

    // Brief card flash
    _cardFlashCtrl.forward(from: 0);

    // Notify controller (updates stars etc.)
    ctrl.onObjectTapped();
    AnalyticsService.instance.objectSpoken(objectId: obj.id, text: obj.label);

    // Trigger Twinkle celebration
    _twinkleKey.currentState?.playCelebration();

    // Speak ONLY the vocabulary word.
    // Unlock interaction ONLY after TTS fully completes.
    // TtsService.instance.speakWord(
    //   obj.label,
    //   onDone: () {
    //     if (!mounted) return;
    //     setState(() {
    //       _audioLocked = false;
    //       _mascotCelebrating = false;
    //     });
    //     // Controller already shows celebration banner;
    //     // if glowLevel < 5 the banner dismiss triggers next round.
    //     // If glowLevel == 5, controller triggers completion.
    //   },
    // );
    TtsService.instance.speakWord(
  obj.label,
  onDone: () {
    if (!mounted) return;

    setState(() {
      _audioLocked = false;
      _mascotCelebrating = false;
    });

    final ctrl =
        Provider.of<TeachController>(context, listen: false);

    if (ctrl.glowLevel < 5) {
      Future.delayed(
        const Duration(milliseconds: 400),
        _onRoundCelebrationDone,
      );
    }
  },
);
  }

  // ── Round celebration done ────────────────────────────────────────────────

  void _onRoundCelebrationDone() {
    final ctrl = Provider.of<TeachController>(context, listen: false);
    ctrl.onRoundCelebrationDone();
    if (ctrl.glowLevel >= 5) return;

    Future.delayed(SproutDurations.nextRoundDelay, () {
      if (!mounted) return;
      final nextIdx = ctrl.roundIndex + 1;
      if (nextIdx < ctrl.sessionObjects.length) {
        setState(() {
          _tapped = false;
          _audioLocked = false;
          _generation++;
        });
        ctrl.startRound(nextIdx);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _cardKey.currentState?.animateIn();
        });
      }
    });
  }

  // ── Sleep ─────────────────────────────────────────────────────────────────

  void _enterSleep() {
    if (!mounted || _showSleepOverlay) return;
    setState(() => _showSleepOverlay = true);
  }

  void _wakeUp(TeachController ctrl) {
    TtsService.instance.stop();
    setState(() {
      _showSleepOverlay = false;
      _drowsy = false;
      _audioLocked = false;
    });
    ctrl.onWakeUp();
    _resetDrowsyTimer();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Consumer<TeachController>(
      builder: (context, ctrl, _) {
        if (ctrl.appState == AppState.sleeping && !_showSleepOverlay) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _enterSleep());
        }
        final obj = ctrl.currentObject;

        return Scaffold(
          body: GestureDetector(
            // Background tap — only when nothing locked
            onTap: () {
              if (_tapped || _audioLocked) return;
              if (ctrl.isSleeping) {
                _wakeUp(ctrl);
              } else {
                _resetDrowsyTimer();
                ctrl.onBackgroundTapped();
              }
            },
            behavior: HitTestBehavior.opaque,
            child: NightSkyBackground(
              child: SafeArea(
                // NO nested scroll — SafeArea + LayoutBuilder + fixed Column
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;

                    // ── Breakpoints ──────────────────────────────────────
                    final isMobile = w < 600;
                    final isTablet = w >= 600 && w < 960;
                    // Desktop: side-by-side Twinkle + card layout

                    final twinkleSize = isMobile ? 140.0
                        : isTablet ? 180.0 : 220.0;
                    final starIconSize = isMobile ? 38.0
                        : isTablet ? 46.0 : 54.0;
                    final cardMaxW = isMobile ? (w - 48)
                        : isTablet ? 380.0 : 440.0;
                    final cardMaxH = isMobile
                        ? (h - twinkleSize - starIconSize * 2 - 80)
                            .clamp(180.0, 360.0)
                        : (h - starIconSize * 2 - 64).clamp(200.0, 480.0);

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // ── Main layout (NO scroll) ──────────────────────
                        _buildMainLayout(
                          obj, ctrl, w, h,
                          isMobile: isMobile,
                          isTablet: isTablet,
                          twinkleSize: twinkleSize,
                          starIconSize: starIconSize,
                          cardMaxW: cardMaxW,
                          cardMaxH: cardMaxH,
                        ),

                        // // ── Feedback banner ──────────────────────────────
                        // if (ctrl.showRoundCelebration)
                        //   Positioned(
                        //     top: starIconSize * 2 + 16,
                        //     left: 24,
                        //     right: 24,
                        //     child: Center(
                        //       child: FeedbackBanner(
                        //         key: ValueKey(
                        //             'fb_${ctrl.glowLevel}_$_generation'),
                        //         message: ctrl.feedbackMessage,
                        //         onDismissed: _onRoundCelebrationDone,
                        //       ),
                        //     ),
                        //   ),

                        // ── Sleep overlay ────────────────────────────────
                        if (_showSleepOverlay)
                          _buildSleepOverlay(ctrl, twinkleSize),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Layout builder ─────────────────────────────────────────────────────────

  Widget _buildMainLayout(
    TeachObject obj,
    TeachController ctrl,
    double w,
    double h, {
    required bool isMobile,
    required bool isTablet,
    required double twinkleSize,
    required double starIconSize,
    required double cardMaxW,
    required double cardMaxH,
  }) {
    final isDesktop = !isMobile && !isTablet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Stars row (always at top) ──────────────────────────────────
        Padding(
          padding: EdgeInsets.fromLTRB(
              isMobile ? 16 : 32, isMobile ? 12 : 16,
              isMobile ? 16 : 32, 0),
          child: StarProgressBar(
            earned: ctrl.glowLevel,
            iconSize: starIconSize,
          ),
        ),

        // ── Main content ───────────────────────────────────────────────
        Expanded(
          child: isDesktop
              ? _buildDesktopLayout(obj, ctrl, twinkleSize, cardMaxW, cardMaxH)
              : _buildMobileLayout(obj, ctrl, twinkleSize, cardMaxW, cardMaxH,
                  isMobile: isMobile),
        ),
      ],
    );
  }

  // ── Mobile / tablet: vertical stack ──────────────────────────────────────

  Widget _buildMobileLayout(
    TeachObject obj,
    TeachController ctrl,
    double twinkleSize,
    double cardMaxW,
    double cardMaxH, {
    required bool isMobile,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Twinkle
        if (!_showSleepOverlay)
          TwinkleWidget(
            key: _twinkleKey,
            glowLevel: ctrl.glowLevel,
            isSleeping: ctrl.isSleeping,
            isDrowsy: _drowsy,
            isCelebrating: _mascotCelebrating,
            size: twinkleSize,
          ),

        // Object card
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 40),
          child: _buildCard(obj, ctrl, cardMaxW, cardMaxH),
        ),
      ],
    );
  }

  // ── Desktop: side-by-side ─────────────────────────────────────────────────

  Widget _buildDesktopLayout(
    TeachObject obj,
    TeachController ctrl,
    double twinkleSize,
    double cardMaxW,
    double cardMaxH,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: Twinkle
        if (!_showSleepOverlay)
          TwinkleWidget(
            key: _twinkleKey,
            glowLevel: ctrl.glowLevel,
            isSleeping: ctrl.isSleeping,
            isDrowsy: _drowsy,
            isCelebrating: _mascotCelebrating,
            size: twinkleSize,
          ),

        // Right: Object card
        _buildCard(obj, ctrl, cardMaxW, cardMaxH),
      ],
    );
  }

  // ── Card wrapper ──────────────────────────────────────────────────────────

  Widget _buildCard(
      TeachObject obj, TeachController ctrl, double maxW, double maxH) {
    return AnimatedBuilder(
      animation: _cardFlash,
      builder: (_, child) => Opacity(opacity: _cardFlash.value, child: child),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, maxHeight: maxH),
        child: ObjectCard(
          key: _cardKey,
          object: obj,
          onTapped: _onObjectTapped,
          tapped: _tapped,
          enabled: !_tapped && !_audioLocked &&
              ctrl.appState == AppState.teaching,
        ),
      ),
    );
  }

  // ── Sleep overlay ─────────────────────────────────────────────────────────

  Widget _buildSleepOverlay(TeachController ctrl, double twinkleSize) {
    return GestureDetector(
      onTap: () => _wakeUp(ctrl),
      child: Container(
        color: Colors.black.withAlpha(145),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TwinkleWidget(
                  glowLevel: ctrl.glowLevel,
                  isSleeping: true,
                  size: twinkleSize),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(235),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Text(
                  'Tap to wake Twinkle! 👋',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3E2723),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
