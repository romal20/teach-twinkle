import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Animated 5-star progress row. Each star pops in with a scale bounce
/// when it fills.
class StarProgressIndicator extends StatefulWidget {
  final int glowLevel;

  const StarProgressIndicator({
    super.key,
    required this.glowLevel,
  }) : assert(glowLevel >= 0 && glowLevel <= 5);

  @override
  State<StarProgressIndicator> createState() => _StarProgressIndicatorState();
}

class _StarProgressIndicatorState extends State<StarProgressIndicator>
    with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _scales = [];
  int _prevGlow = 0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      );
      _controllers.add(ctrl);
      _scales.add(
        CurvedAnimation(parent: ctrl, curve: Curves.elasticOut)
            .drive(Tween(begin: 0.5, end: 1.0)),
      );
      // Pre-fill stars already earned on first build
      if (i < widget.glowLevel) ctrl.value = 1.0;
    }
    _prevGlow = widget.glowLevel;
  }

  @override
  void didUpdateWidget(StarProgressIndicator old) {
    super.didUpdateWidget(old);
    if (widget.glowLevel > _prevGlow) {
      // Animate newly filled star
      for (int i = _prevGlow; i < widget.glowLevel; i++) {
        _controllers[i].forward(from: 0);
      }
    } else if (widget.glowLevel < _prevGlow) {
      // Reset on replay
      for (int i = 0; i < 5; i++) {
        _controllers[i].value = i < widget.glowLevel ? 1.0 : 0.0;
      }
    }
    _prevGlow = widget.glowLevel;
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < widget.glowLevel;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ScaleTransition(
            scale: filled ? _scales[i] : const AlwaysStoppedAnimation(1.0),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_outline_rounded,
              color: filled
                  ? SproutColors.accentWarm
                  : Colors.white.withAlpha(60),
              size: 36,
              shadows: filled
                  ? [
                      Shadow(
                        color: SproutColors.accentWarm.withAlpha(180),
                        blurRadius: 12,
                      )
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}
