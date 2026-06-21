import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Animated speech bubble that pops in with a scale + fade when label changes.
class SpeechBubbleWidget extends StatefulWidget {
  final String? currentLabel;

  const SpeechBubbleWidget({super.key, required this.currentLabel});

  @override
  State<SpeechBubbleWidget> createState() => _SpeechBubbleWidgetState();
}

class _SpeechBubbleWidgetState extends State<SpeechBubbleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.6, end: 1.0));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));

    if (widget.currentLabel != null) _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(SpeechBubbleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentLabel != null &&
        widget.currentLabel != oldWidget.currentLabel) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentLabel == null) return const SizedBox.shrink();

    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            color: SproutColors.accentCool,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: SproutColors.accentCool.withAlpha(80),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          child: Text(
            widget.currentLabel!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: SproutColors.backgroundBase,
              height: 1.2,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
