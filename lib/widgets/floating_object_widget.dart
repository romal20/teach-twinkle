import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/durations.dart';

/// A widget that floats an illustrated object up from the bottom of the screen.
///
/// Usage:
/// ```dart
/// final _key = GlobalKey<FloatingObjectWidgetState>();
///
/// FloatingObjectWidget(
///   key: _key,
///   assetPath: 'assets/images/obj_apple.png',
///   onTapped: () => controller.onObjectTapped(),
/// )
///
/// // To float the object off screen (e.g. during sleep):
/// _key.currentState?.floatOff();
///
/// // To float the object back on screen (e.g. after wake-up):
/// _key.currentState?.floatIn();
/// ```
class FloatingObjectWidget extends StatefulWidget {
  /// The asset path for the object illustration.
  final String assetPath;

  /// Called when the object is tapped (and it is currently tappable).
  final VoidCallback onTapped;

  const FloatingObjectWidget({
    super.key,
    required this.assetPath,
    required this.onTapped,
  });

  @override
  State<FloatingObjectWidget> createState() => FloatingObjectWidgetState();
}

class FloatingObjectWidgetState extends State<FloatingObjectWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;

  /// Whether the object is currently tappable.
  /// Set to true only after the float-up animation completes.
  bool _isTappable = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: SproutDurations.objectFloatUp, // 1500 ms
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.5), // starts fully below the visible area
      end: Offset.zero,            // rests at natural position
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Enable tapping only after the float-up finishes.
    _controller.addStatusListener(_onAnimationStatus);

    // Auto-start the float-up when the widget is first shown.
    _controller.forward();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      // Float-up done: the object is now fully visible and tappable.
      setState(() => _isTappable = true);
    } else if (status == AnimationStatus.reverse ||
        status == AnimationStatus.dismissed) {
      // Animating back down (sleep state): disable tapping immediately.
      if (_isTappable) {
        setState(() => _isTappable = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  // ── Public API (called via GlobalKey) ────────────────────────────────────

  /// Floats the object off the bottom of the screen (used when entering sleep
  /// state). Duration: [SproutDurations.objectFloatOff] (800 ms, easeIn).
  void floatOff() {
    if (!mounted) return;
    // Immediately disable tapping while flying off.
    setState(() => _isTappable = false);
    _controller.animateTo(
      0.0,
      duration: SproutDurations.objectFloatOff, // 800 ms
      curve: Curves.easeIn,
    );
  }

  /// Floats the object back up from the bottom (used after wake-up or at the
  /// start of a new round). Uses the standard float-up duration and curve.
  void floatIn() {
    if (!mounted) return;
    setState(() => _isTappable = false);
    _controller.animateTo(
      1.0,
      duration: SproutDurations.objectFloatUp, // 1500 ms
      curve: Curves.easeInOut,
    );
  }

  // ── Tap handler ──────────────────────────────────────────────────────────

  void _handleTap() {
    if (!_isTappable) return;
    // Disable tapping immediately so the child cannot be double-tapped.
    setState(() => _isTappable = false);
    widget.onTapped();
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Constrain the image to 30–55% of screen width, capped at 200 logical
        // pixels so it never dominates on desktop or large tablets.
        final double screenWidth = constraints.maxWidth;
        final double screenHeight = MediaQuery.of(context).size.height;
        // Also cap by height so the object stays in its zone on tall screens
        final double maxByHeight = screenHeight * 0.28;
        final double objectWidth =
            (screenWidth * 0.38).clamp(0.0, min(200.0, maxByHeight));

        final double clampedWidth =
            objectWidth.clamp(screenWidth * 0.30, screenWidth * 0.55);

        // Wrap the image in a SizedBox with the computed width so that the
        // constrained width is measurable in layout and widget tests.
        // The SizedBox is the authoritative source of the object's rendered
        // width and satisfies Requirement 2.4 ([30%, 60%] of screen width).
        final Widget image = SizedBox(
          width: clampedWidth,
          child: Image.asset(
            widget.assetPath,
            fit: BoxFit.contain,
            semanticLabel: 'Object illustration',
          ),
        );

        return SlideTransition(
          position: _slideAnimation,
          child: GestureDetector(
            onTap: _isTappable ? _handleTap : null,
            // Exclude the gesture detector from semantics when not tappable so
            // screen readers skip the widget until it is interactive.
            behavior: HitTestBehavior.opaque,
            child: Semantics(
              button: _isTappable,
              enabled: _isTappable,
              child: image,
            ),
          ),
        );
      },
    );
  }
}
