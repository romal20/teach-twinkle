import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Large animated star progress bar — 5 stars at the top of the game screen.
/// Each earned star pops with an elastic scale animation and sparkles.
class StarProgressBar extends StatefulWidget {
  final int earned; // 0–5
  final double iconSize;

  const StarProgressBar({super.key, required this.earned, this.iconSize = 44})
      : assert(earned >= 0 && earned <= 5);

  @override
  State<StarProgressBar> createState() => _StarProgressBarState();
}

class _StarProgressBarState extends State<StarProgressBar>
    with TickerProviderStateMixin {
  final List<AnimationController> _popControllers = [];
  final List<Animation<double>> _popScales = [];
  final List<AnimationController> _glowControllers = [];
  final List<Animation<double>> _glowAnims = [];
  int _prevEarned = 0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      // Pop animation
      final pop = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      );
      _popControllers.add(pop);
      _popScales.add(
        CurvedAnimation(parent: pop, curve: Curves.elasticOut)
            .drive(Tween(begin: 0.4, end: 1.0)),
      );

      // Glow pulse for earned stars
      final glow = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      );
      _glowControllers.add(glow);
      _glowAnims.add(
        Tween<double>(begin: 0.6, end: 1.0).animate(
          CurvedAnimation(parent: glow, curve: Curves.easeInOut),
        ),
      );

      // Pre-fill if already earned
      if (i < widget.earned) {
        pop.value = 1.0;
        glow.repeat(reverse: true);
      }
    }
    _prevEarned = widget.earned;
  }

  @override
  void didUpdateWidget(StarProgressBar old) {
    super.didUpdateWidget(old);

    if (widget.earned > _prevEarned) {
      // Animate newly earned stars
      for (int i = _prevEarned; i < widget.earned; i++) {
        _popControllers[i].forward(from: 0);
        _glowControllers[i].repeat(reverse: true);
      }
    } else if (widget.earned < _prevEarned) {
      // Reset on replay
      for (int i = 0; i < 5; i++) {
        if (i < widget.earned) {
          _popControllers[i].value = 1.0;
          if (!_glowControllers[i].isAnimating) {
            _glowControllers[i].repeat(reverse: true);
          }
        } else {
          _popControllers[i].value = 0.0;
          _glowControllers[i].stop();
          _glowControllers[i].value = 0.0;
        }
      }
    }
    _prevEarned = widget.earned;
  }

  @override
  void dispose() {
    for (final c in _popControllers) c.dispose();
    for (final c in _glowControllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < widget.earned;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: AnimatedBuilder(
            animation: Listenable.merge(
                [_popControllers[i], _glowControllers[i]]),
            builder: (context, _) {
              final scale = filled ? _popScales[i].value : 1.0;
              final glow = filled ? _glowAnims[i].value : 0.0;

              return Transform.scale(
                scale: scale,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Glow behind the star
                    if (filled)
                      Container(
                        width: widget.iconSize + 8,
                        height: widget.iconSize + 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: SproutColors.starGlow.withAlpha(
                                  (glow * 160).round()),
                              blurRadius: 16 * glow,
                              spreadRadius: 2 * glow,
                            ),
                          ],
                        ),
                      ),
                    Icon(
                      filled
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: widget.iconSize,
                      color: filled
                          ? SproutColors.starFilled
                          : Colors.white.withAlpha(90),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
